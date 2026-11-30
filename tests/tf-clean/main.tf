resource "aws_iam_policy" "reader" {
  name   = "reader"
  policy = jsonencode({ Version = "2012-10-17", Statement = [{ Effect = "Allow", Action = ["s3:GetObject"], Resource = "arn:aws:s3:::reports/*" }] })
  tags   = { owner = "platform" }
}
resource "aws_security_group" "web" {
  name = "web"
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { team = "web" }
}
resource "aws_instance" "app" {
  ami           = "ami-12345678"
  instance_type = "t3.small"
  tags          = { owner = "web-team", env = "dev" }
}
