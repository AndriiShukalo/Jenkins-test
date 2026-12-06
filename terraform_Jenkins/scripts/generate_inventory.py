import json
import sys


def generate_inventory(data):
    
    outputs = data
    
    lines = ["[Jenkins]"]

    # Extract values for hosts.ini from Terraform outputs
    hosts = outputs.get("ec2_instance_id", {}).get("value", [])
    aws_region = outputs.get("aws_region", {}).get("value", [])
    s3_transfer_bucket = outputs.get("s3_ansible_bucket", {}).get("value", [])

    hosts = [hosts]
    for index, id in enumerate(hosts, start=1):
        lines.append(f"Jenkins-instance{index} ansible_host={id}")
    

    lines.append("")
    lines.append("[Jenkins:vars]")
    lines.append("ansible_connection=amazon.aws.aws_ssm")
    lines.append(f"ansible_aws_ssm_region={aws_region}")
    lines.append(f"ansible_aws_ssm_bucket_name={s3_transfer_bucket}")


    return "\n".join(lines)
  


def main():
    if len(sys.argv) != 2:
        print(f"Usage: {sys.argv[0]} <terraform_outputs.json>", file=sys.stderr)
        sys.exit(1)

    with open(sys.argv[1], "r") as file:
        data = json.load(file)

    print(generate_inventory(data))



if __name__ == "__main__":
    main()