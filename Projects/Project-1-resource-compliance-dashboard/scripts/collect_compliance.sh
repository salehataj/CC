#!/usr/bin/env bash

set -Eeuo pipefail

# ==========================================================
# AWS RESOURCE INVENTORY AND COMPLIANCE COLLECTOR
# Runs on the dashboard EC2 instance.
# ==========================================================

PROJECT="aws-resource-compliance-dashboard"
ENVIRONMENT="development"
REGION="ap-southeast-1"

VPC_ID="vpc-0ee29b2e9f4c4e2c7"

DASHBOARD_INSTANCE_ID="i-08a2c110cb68c09b9"
MANAGED_INSTANCE_1="i-0f9c00037c0a60d04"
MANAGED_INSTANCE_2="i-01fdf086abb022ecd"

DASHBOARD_SG_ID="sg-004da0d741319dce2"
MANAGED_SG_ID="sg-07790ab8211969800"

SSH_ALLOWED_CIDR="4.240.18.225/32"
BROWSER_ALLOWED_CIDR="103.167.159.247/32"

REPORT_DIR="/opt/aws-resource-compliance-dashboard/reports"
REPORT_FILE="${REPORT_DIR}/status.json"
TEMP_FILE="${REPORT_DIR}/status.json.tmp"

REQUIRED_TAGS=("Project" "Environment" "Owner" "ManagedBy")

# ----------------------------------------------------------
# Prerequisites
# ----------------------------------------------------------

for command in aws jq curl; do
    if ! command -v "$command" >/dev/null 2>&1; then
        echo "ERROR: Required command not found: $command"
        exit 1
    fi
done

mkdir -p "$REPORT_DIR"

cleanup() {
    rm -f "$TEMP_FILE"
}
trap cleanup EXIT

echo "============================================"
echo " AWS RESOURCE COMPLIANCE COLLECTOR"
echo "============================================"

# ----------------------------------------------------------
# 1. Verify AWS authentication
# ----------------------------------------------------------

echo "[1/7] Checking AWS authentication..."

if ! aws sts get-caller-identity \
    --region "$REGION" >/dev/null 2>&1; then
    echo "ERROR: AWS authentication failed."
    exit 1
fi

# ----------------------------------------------------------
# 2. Collect EC2 instances in the project VPC
# ----------------------------------------------------------

echo "[2/7] Collecting project EC2 instances..."

if ! INSTANCE_DATA=$(aws ec2 describe-instances \
    --region "$REGION" \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --query 'Reservations[].Instances[]' \
    --output json); then
    echo "ERROR: Failed to collect EC2 instances."
    exit 1
fi

INSTANCE_COUNT=$(jq 'length' <<< "$INSTANCE_DATA")

echo "Instances discovered: $INSTANCE_COUNT"

# ----------------------------------------------------------
# 3. Collect security groups in the project VPC
# ----------------------------------------------------------

echo "[3/7] Collecting security groups..."

if ! SG_DATA=$(aws ec2 describe-security-groups \
    --region "$REGION" \
    --filters "Name=vpc-id,Values=$VPC_ID" \
    --query 'SecurityGroups[]' \
    --output json); then
    echo "ERROR: Failed to collect security groups."
    exit 1
fi

# ----------------------------------------------------------
# 4. Check Nginx health
# ----------------------------------------------------------

echo "[4/7] Checking Nginx health..."

if curl -kfsS --max-time 5 \
    https://127.0.0.1/health.html 2>/dev/null \
    | grep -q "Nginx Health Status: HEALTHY"; then
    DASHBOARD_HEALTH="HEALTHY"
else
    DASHBOARD_HEALTH="UNHEALTHY"
fi

HEALTH_DATA='{}'

while IFS=$'\t' read -r INSTANCE_ID PRIVATE_IP; do

    [[ -z "$INSTANCE_ID" ]] && continue

    if [[ "$INSTANCE_ID" == "$DASHBOARD_INSTANCE_ID" ]]; then
        INSTANCE_HEALTH="$DASHBOARD_HEALTH"

    elif [[ -n "$PRIVATE_IP" && "$PRIVATE_IP" != "null" ]] \
        && curl -fsS --max-time 5 \
        "http://${PRIVATE_IP}/health.html" >/dev/null 2>&1; then
        INSTANCE_HEALTH="HEALTHY"

    else
        INSTANCE_HEALTH="UNHEALTHY"
    fi

    HEALTH_DATA=$(jq -c \
        --arg id "$INSTANCE_ID" \
        --arg health "$INSTANCE_HEALTH" \
        '. + {($id): $health}' <<< "$HEALTH_DATA")

    echo "$INSTANCE_ID: $INSTANCE_HEALTH"

done < <(
    jq -r '.[] |
        [.InstanceId, (.PrivateIpAddress // "")] |
        @tsv' <<< "$INSTANCE_DATA"
)

# ----------------------------------------------------------
# 5. Evaluate compliance
# ----------------------------------------------------------

echo "[5/7] Evaluating compliance..."

TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

REQUIRED_TAG_JSON=$(
    printf '%s\n' "${REQUIRED_TAGS[@]}" |
    jq -R . |
    jq -s .
)

if ! REPORT=$(jq -n \
    --arg timestamp "$TIMESTAMP" \
    --arg project "$PROJECT" \
    --arg environment "$ENVIRONMENT" \
    --arg vpc_id "$VPC_ID" \
    --arg dashboard_id "$DASHBOARD_INSTANCE_ID" \
    --arg managed_1 "$MANAGED_INSTANCE_1" \
    --arg managed_2 "$MANAGED_INSTANCE_2" \
    --arg dashboard_sg "$DASHBOARD_SG_ID" \
    --arg managed_sg "$MANAGED_SG_ID" \
    --arg ssh_cidr "$SSH_ALLOWED_CIDR" \
    --arg browser_cidr "$BROWSER_ALLOWED_CIDR" \
    --argjson instances "$INSTANCE_DATA" \
    --argjson security_groups "$SG_DATA" \
    --argjson health "$HEALTH_DATA" \
    --argjson required_tags "$REQUIRED_TAG_JSON" \
'
def tag_value($tags; $key):
    ([$tags[]? |
        select(.Key == $key) |
        .Value][0] // null);

def expected_rules($group_id):
    if $group_id == $dashboard_sg then
        [
            "tcp|22|22|" + $ssh_cidr + "|",
            "tcp|80|80|" + $browser_cidr + "|",
            "tcp|443|443|" + $browser_cidr + "|"
        ]
    elif $group_id == $managed_sg then
        [
            "tcp|22|22|" + $ssh_cidr + "|",
            "tcp|80|80||" + $dashboard_sg
        ]
    else
        []
    end;

def actual_rules($group):
    [
        $group.IpPermissions[]? as $p
        |
        (
            $p.IpRanges[]? |
            "\($p.IpProtocol)|\($p.FromPort // "all")|\($p.ToPort // "all")|\(.CidrIp)|"
        ),
        (
            $p.Ipv6Ranges[]? |
            "\($p.IpProtocol)|\($p.FromPort // "all")|\($p.ToPort // "all")|\(.CidrIpv6)|"
        ),
        (
            $p.UserIdGroupPairs[]? |
            "\($p.IpProtocol)|\($p.FromPort // "all")|\($p.ToPort // "all")||\(.GroupId)"
        ),
        (
            $p.PrefixListIds[]? |
            "\($p.IpProtocol)|\($p.FromPort // "all")|\($p.ToPort // "all")|PREFIX:\(.PrefixListId)|"
        )
    ] | sort;

def group_compliant($group_id):
    ([$security_groups[] |
        select(.GroupId == $group_id)][0] // null) as $group
    |
    if $group == null then
        false
    else
        actual_rules($group) ==
        (expected_rules($group_id) | sort)
    end;

def exposed_ports($attached):
    [
        $attached[] as $attachment
        |
        ([$security_groups[] |
            select(.GroupId == $attachment.GroupId)][0] // null) as $group
        |
        if $group == null then
            empty
        else
            $group.IpPermissions[]? as $p
            |
            {
                security_group: $attachment.GroupId,
                protocol: $p.IpProtocol,
                from_port: ($p.FromPort // "all"),
                to_port: ($p.ToPort // "all"),
                sources: [
                    $p.IpRanges[]?.CidrIp,
                    $p.Ipv6Ranges[]?.CidrIpv6,
                    $p.UserIdGroupPairs[]?.GroupId,
                    $p.PrefixListIds[]?.PrefixListId
                ]
            }
        end
    ];

[
    $instances[] as $instance
    |
    ($instance.Tags // []) as $tags
    |
    ($instance.InstanceId) as $id
    |
    (if $id == $dashboard_id then
        "Dashboard"
     else
        "Managed"
     end) as $expected_role
    |
    (if $id == $dashboard_id then
        $dashboard_sg
     else
        $managed_sg
     end) as $expected_sg
    |
    ($instance.SecurityGroups // []) as $attached
    |
    ([$attached[].GroupId] | sort) as $attached_ids
    |
    ([$expected_sg] | sort) as $expected_sg_ids
    |
    [
        $required_tags[] as $required
        |
        select(
            tag_value($tags; $required) == null
            or tag_value($tags; $required) == ""
        )
        |
        $required
    ] as $missing_tags
    |
    [
        if tag_value($tags; "Project") != $project
        then "Project" else empty end,
        if tag_value($tags; "Environment") != $environment
        then "Environment" else empty end,
        if tag_value($tags; "Role") != $expected_role
        then "Role" else empty end
    ] as $tag_mismatches
    |
    (
        if $attached_ids != $expected_sg_ids then
            ["Attached security groups do not match expected role."]
        else
            []
        end
    ) as $attachment_violations
    |
    (
        if group_compliant($expected_sg) then
            []
        else
            ["Security-group inbound rules do not match approved rules."]
        end
    ) as $rule_violations
    |
    ($missing_tags + $tag_mismatches) as $tag_violations
    |
    ($attachment_violations + $rule_violations) as $sg_violations
    |
    ($health[$id] // "UNKNOWN") as $nginx
    |
    {
        instance_id: $id,
        private_ip: ($instance.PrivateIpAddress // "N/A"),
        state: $instance.State.Name,
        role: $expected_role,
        tags: {
            Project: tag_value($tags; "Project"),
            Environment: tag_value($tags; "Environment"),
            Owner: tag_value($tags; "Owner"),
            ManagedBy: tag_value($tags; "ManagedBy"),
            Role: tag_value($tags; "Role")
        },
        missing_tags: $missing_tags,
        tag_mismatches: $tag_mismatches,
        security_groups: $attached_ids,
        security_group_violations: $sg_violations,
        exposed_ports: exposed_ports($attached),
        nginx_health: $nginx,
        compliance: (
            if ($tag_violations | length) > 0
               or ($sg_violations | length) > 0
               or $instance.State.Name != "running"
               or $nginx != "HEALTHY"
            then "FAIL"
            else "PASS"
            end
        )
    }
]
| . as $results
| {
    project: $project,
    environment: $environment,
    vpc_id: $vpc_id,
    collected_at: $timestamp,
    instance_count: ($results | length),
    expected_instance_count: 3,
    instance_count_check: (
        if (
            ($results | length) == 3
            and ([$results[].instance_id] | index($dashboard_id)) != null
            and ([$results[].instance_id] | index($managed_1)) != null
            and ([$results[].instance_id] | index($managed_2)) != null
        )
        then "PASS"
        else "FAIL"
        end
    ),
    overall_status: (
        if (
            ($results | length) == 3
            and ([$results[].instance_id] | index($dashboard_id)) != null
            and ([$results[].instance_id] | index($managed_1)) != null
            and ([$results[].instance_id] | index($managed_2)) != null
            and all($results[]; .compliance == "PASS")
        )
        then "PASS"
        else "FAIL"
        end
    ),
    instances: $results
}
'); then
    echo "ERROR: Failed to build compliance JSON."
    exit 1
fi

# ----------------------------------------------------------
# 6. Validate and publish report
# ----------------------------------------------------------

echo "[6/7] Validating and publishing report..."

if ! jq empty <<< "$REPORT"; then
    echo "ERROR: Generated report is invalid JSON."
    exit 1
fi

printf '%s\n' "$REPORT" > "$TEMP_FILE"
chmod 0644 "$TEMP_FILE"

# Atomic replacement protects the previous valid report.
mv "$TEMP_FILE" "$REPORT_FILE"

# ----------------------------------------------------------
# 7. Display result
# ----------------------------------------------------------

echo "[7/7] Collection summary..."

OVERALL_STATUS=$(jq -r '.overall_status' "$REPORT_FILE")

echo "============================================"
echo " COLLECTION COMPLETED"
echo "============================================"
echo "Instances collected: $INSTANCE_COUNT"
echo "Overall status: $OVERALL_STATUS"
echo "Report: $REPORT_FILE"
echo "Collection time: $TIMESTAMP"

if [[ "$OVERALL_STATUS" != "PASS" ]]; then
    echo "COMPLIANCE VIOLATIONS DETECTED."
    exit 2
fi

echo "ALL CHECKS PASSED."
exit 0
