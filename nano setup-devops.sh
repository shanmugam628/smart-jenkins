#!/bin/bash

set -e

echo "🔄 Updating system..."
sudo apt update -y

echo "☕ Installing Java (required for Jenkins)..."
sudo apt install -y openjdk-17-jdk

echo "🐳 Installing Docker..."
sudo apt install -y docker.io

echo "▶️ Starting Docker..."
sudo systemctl start docker
sudo systemctl enable docker

echo "🔐 Fixing Docker permissions..."
sudo usermod -aG docker ubuntu
sudo usermod -aG docker jenkins || true

echo "🔑 Adding Jenkins key..."
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee \
/usr/share/keyrings/jenkins-keyring.asc > /dev/null

echo "📦 Adding Jenkins repository..."
echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] \
https://pkg.jenkins.io/debian-stable binary/ | sudo tee \
/etc/apt/sources.list.d/jenkins.list > /dev/null

echo "🔄 Updating again..."
sudo apt update -y

echo "🚀 Installing Jenkins..."
sudo apt install -y jenkins

echo "▶️ Starting Jenkins..."
sudo systemctl start jenkins
sudo systemctl enable jenkins

echo "🔐 Giving Jenkins access to Docker..."
sudo usermod -aG docker jenkins

echo "🔁 Restarting Jenkins..."
sudo systemctl restart jenkins

echo "🔥 Opening ports..."
sudo ufw allow 8080 || true
sudo ufw allow 80 || true

echo ""
echo "✅ Setup Completed!"
echo "🌐 Jenkins: http://<EC2-PUBLIC-IP>:8080"
echo ""
echo "🔑 Jenkins Admin Password:"
sudo cat /var/lib/jenkins/secrets/initialAdminPassword

echo ""
echo "🧪 Testing Docker:"
docker --version
docker run hello-world || true
