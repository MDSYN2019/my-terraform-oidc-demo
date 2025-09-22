#!/usr/bin/env bash
set -euo pipefail

VPC_ID="vpc-040090c9df50aaafa"
NAT_ID="nat-0bff33a9bf6ebf738"
IGW_ID="igw-07312a549d54c1340"

echo "== EKS =="
# (you have no clusters, but this is harmless)
for c in $(aws eks list-clusters --query 'clusters[]' --output text 2>/dev/null || true); do
  echo "Deleting cluster $c ..."
  for ng in $(aws eks list-nodegroups --cluster-name "$c" --query 'nodegroups[]' --output text 2>/dev/null || true); do
    aws eks delete-nodegroup --cluster-name "$c" --nodegroup-name "$ng"
    aws eks wait nodegroup-deleted --cluster-name "$c" --nodegroup-name "$ng"
  done
  aws eks delete-cluster --name "$c" || true
  aws eks wait cluster-deleted --name "$c" || true
done

echo "== NAT Gateway =="
if aws ec2 describe-nat-gateways --nat-gateway-ids "$NAT_ID" >/dev/null 2>&1; then
  ALLOC_ID=$(aws ec2 describe-nat-gateways --nat-gateway-ids "$NAT_ID" \
    --query 'NatGateways[0].NatGatewayAddresses[0].AllocationId' --output text 2>/dev/null || true)
  aws ec2 delete-nat-gateway --nat-gateway-id "$NAT_ID" || true
  # wait until the NAT GW is fully deleted
  while :; do
    state=$(aws ec2 describe-nat-gateways --nat-gateway-ids "$NAT_ID" \
      --query 'NatGateways[0].State' --output text 2>/dev/null || echo "deleted")
    [[ "$state" == "deleted" || "$state" == "None" ]] && break
    echo "Waiting for NAT $NAT_ID to delete (state=$state)..."; sleep 15
  done
  if [[ -n "${ALLOC_ID:-}" && "$ALLOC_ID" != "None" ]]; then
    aws ec2 release-address --allocation-id "$ALLOC_ID" || true
  fi
fi

echo "== Detach & delete IGW =="
aws ec2 detach-internet-gateway --internet-gateway-id "$IGW_ID" --vpc-id "$VPC_ID" || true
aws ec2 delete-internet-gateway --internet-gateway-id "$IGW_ID" || true

echo "== Delete VPC endpoints (if any) =="
for vpce in $(aws ec2 describe-vpc-endpoints --filters Name=vpc-id,Values="$VPC_ID" \
            --query 'VpcEndpoints[].VpcEndpointId' --output text); do
  aws ec2 delete-vpc-endpoints --vpc-endpoint-ids "$vpce" || true
done

echo "== Delete subnets =="
for sn in $(aws ec2 describe-subnets --filters Name=vpc-id,Values="$VPC_ID" \
          --query 'Subnets[].SubnetId' --output text); do
  aws ec2 delete-subnet --subnet-id "$sn" || true
done

echo "== Delete non-main route tables =="
for rt in $(aws ec2 describe-route-tables --filters Name=vpc-id,Values="$VPC_ID" \
          --query 'RouteTables[?Associations[?Main!=`true`]].RouteTableId' --output text); do
  aws ec2 delete-route-table --route-table-id "$rt" || true
done

echo "== Delete non-default security groups =="
for sg in $(aws ec2 describe-security-groups --filters Name=vpc-id,Values="$VPC_ID" \
          --query 'SecurityGroups[?GroupName!=`default`].GroupId' --output text); do
  aws ec2 delete-security-group --group-id "$sg" || true
done

echo "== Delete the VPC =="
aws ec2 delete-vpc --vpc-id "$VPC_ID" || true

echo "== Verify =="
aws ec2 describe-vpcs --query 'Vpcs[].VpcId'
aws ec2 describe-nat-gateways --query 'NatGateways[].NatGatewayId'
aws ec2 describe-internet-gateways --query 'InternetGateways[].InternetGatewayId'
echo "Cleanup complete."
