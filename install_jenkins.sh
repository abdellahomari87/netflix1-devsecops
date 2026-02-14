#!/bin/bash
set -e

# 1. Nettoyage des anciennes tentatives (optionnel mais propre)
sudo rm -f /usr/share/keyrings/jenkins-keyring.asc

# 2. Téléchargement de la clé correcte
# Note : On utilise --dearmor pour que le format soit compatible avec toutes les versions d'apt
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo gpg --dearmor -o /usr/share/keyrings/jenkins-keyring.gpg

# 3. Ajout du dépôt avec le lien explicite vers la clé (signed-by)
# Attention au suffixe .gpg ici !
echo "deb [signed-by=/usr/share/keyrings/jenkins-keyring.gpg] https://pkg.jenkins.io/debian-stable binary/" | sudo tee /etc/apt/sources.list.d/jenkins.list > /dev/null

# 4. Update et Install
sudo apt update
sudo apt install -y fontconfig openjdk-17-jre
sudo apt install -y jenkins

# 2. Suppression du Setup Wizard & Définition du chemin JCasC
sudo mkdir -p /etc/systemd/system/jenkins.service.d/
cat <<EOF | sudo tee /etc/systemd/system/jenkins.service.d/override.conf
[Service]
Environment="JAVA_OPTS=-Djava.awt.headless=true -Djenkins.install.runSetupWizard=false"
Environment="CASC_JENKINS_CONFIG=/var/lib/jenkins/jenkins.yaml"
EOF

# 3. Copie de la configuration JCasC au bon endroit
sudo cp jenkins.yaml /var/lib/jenkins/jenkins.yaml
sudo chown jenkins:jenkins /var/lib/jenkins/jenkins.yaml

# 4. Installation des Plugins
wget https://github.com/jenkinsci/plugin-installation-manager-tool/releases/download/2.13.0/jenkins-plugin-manager-2.13.0.jar
sudo java -jar jenkins-plugin-manager-2.13.0.jar \
  --war /usr/share/java/jenkins.war \
  --plugin-file plugins.txt \
  --plugin-download-directory /var/lib/jenkins/plugins

# 5. Application des permissions et redémarrage
sudo chown -R jenkins:jenkins /var/lib/jenkins/plugins
sudo systemctl daemon-reload
sudo systemctl restart jenkins

echo "Installation terminée ! Jenkins est accessible sur le port 8080."