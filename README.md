# 🚀 RAJARESHELL

Une console PowerShell personnalisée pour Windows, optimisée pour le développement (Python, Git).



## ✨ Fonctionnalités

### 📂 Navigation & Fichiers
- `rtree` : Génère une arborescence stylisée (ignore les fichiers inutiles comme `node_modules`).
- `..`, `...`, `....` : Navigation rapide vers les dossiers parents.
- `rback` : Retour instantané au dossier précédent.
- `rexplore` : Ouvre le dossier actuel dans l'Explorateur Windows.

### 🐍 Développement
- `rvenv` : Détection, création et activation automatique d'environnements virtuels Python.
- `rfindtext` : Recherche récursive de texte ultra-rapide avec exclusions intelligentes.
- `rbench {cmd}` : Mesure avec précision le temps d'exécution d'un script ou d'une commande.
- `rscratch` : Espace de travail temporaire auto-nettoyant pour tester du code rapidement.

### 🌐 Réseau & Système
- `rport` : Liste les ports en écoute ou identifie le processus bloquant un port précis.
- `rip` : Affiche instantanément vos adresses IP locale et publique.
- `rprofil` : Accès rapide à la configuration pour personnaliser votre shell.

## 🛠 Installation

1. Clonez ce dépôt dans votre dossier de profil PowerShell :
   ```powershell
   cd $HOME\Documents\WindowsPowerShell
   git clone https://github.com/RajareCorp/rajareshell.git
   ```