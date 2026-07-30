resource "aws_security_group" "this" {
  name        = "bastion-sg-${var.ambiente}"
  description = "Security group para el bastion, permite SSH desde IP autorizada"
  vpc_id      = aws_vpc.this.id

  tags = {
    Name = "bastion-sg-${var.ambiente}"
  }

  ingress {
    description = "SSH desde IP autorizada"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["181.64.75.5/32", "190.238.77.128/32", "200.106.13.196/32", "200.121.20.5/32", "200.121.48.211/32", "200.121.48.232/32"] # reemplazar con tu IP real: curl ifconfig.me
  }

  egress {
    description = "Todo el trafico saliente permitido"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "bastion" {
  ami                    = "ami-0b3bb7a84f84c8add" # Ubuntu 24 us-east-1 — verificar vigencia
  instance_type          = var.ambiente == "dev" ? "t3.micro" : "t3.small"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.this.id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_cloudwatch.name

  user_data = <<-USERDATA
    #!/bin/bash
    wget https://s3.amazonaws.com/amazoncloudwatch-agent/ubuntu/amd64/latest/amazon-cloudwatch-agent.deb
    dpkg -i amazon-cloudwatch-agent.deb

    cat > /opt/aws/amazon-cloudwatch-agent/etc/config.json << 'EOF'
{
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/auth.log",
            "log_group_name": "bastion-auth-logs",
            "log_stream_name": "{instance_id}"
          }
        ]
      }
    }
  }
}
EOF
    /opt/aws/amazon-cloudwatch-agent/bin/amazon-cloudwatch-agent-ctl \
  -a fetch-config -m ec2 -s \
  -c file:/opt/aws/amazon-cloudwatch-agent/etc/config.json

systemctl enable amazon-cloudwatch-agent
USERDATA

  tags = {
    Name = "ec2-bastion-${var.ambiente}"
  }

  depends_on = [aws_internet_gateway.this]
}
