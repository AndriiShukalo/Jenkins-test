import json
import sys

def generate_inventory(data):
    
    outputs = data
    
    lines = ["[servers]"]

    # Extract server IPs from Terraform outputs
    hosts = outputs.get("ec2_instance_ip", {}).get("value", [])
    hosts = [hosts]
    for index, ip in enumerate(hosts, start=1):
        lines.append(f"Jenkins{index} ansible_host={ip}")
    

    lines.append("")
    lines.append("[servers:vars]")
    lines.append("ansible_user=ec2-user")
    lines.append("ansible_ssh_private_key_file=~/.ssh/id_rsa")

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