# 🛡️ Windows-Security-Audit

Script PowerShell d'audit de sécurité Windows complet. Analyse votre machine en quelques secondes et génère un rapport HTML professionnel avec toutes les informations de sécurité essentielles.

> 💡 Projet développé dans le cadre de ma formation en Mastère 2 Architecte Système Réseau et Sécurité, pour simuler les audits de sécurité réalisés en entreprise sur les postes Windows.

---

## 📋 Fonctionnalités

| Audit | Description |
|-------|-------------|
| 👤 **Comptes locaux** | Liste des comptes actifs/inactifs, rôles, dernière connexion |
| 🔒 **Politique mots de passe** | Complexité, expiration, historique |
| 🌐 **Ports ouverts** | Ports en écoute, processus associés, détection des ports à risque |
| 🛡️ **Windows Defender** | État de la protection temps réel, date du dernier scan |
| 🔄 **Mises à jour** | Détection des patches manquants |
| ⚙️ **Services actifs** | Liste des services en cours d'exécution |

---

## 📁 Structure du projet
Windows-Security-Audit/
│
├── scripts/
│   └── Invoke-SecurityAudit.ps1   # Script principal d'audit
└── reports/
└── security-audit.html        # Rapport HTML généré automatiquement

---

## ⚙️ Prérequis

- Windows 10 / 11
- PowerShell 5.1 ou PowerShell 7+
- Droits administrateur recommandés pour un audit complet
- Aucune dépendance externe — fonctionne nativement

---

## 🚀 Installation

```powershell
# Cloner le repo
git clone https://github.com/kamgangriki/Windows-Security-Audit.git
cd Windows-Security-Audit

# Autoriser l'exécution des scripts
Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned
```

---

## 📖 Utilisation

### Lancer l'audit

```powershell
cd scripts
.\Invoke-SecurityAudit.ps1
```

Le rapport HTML s'ouvre automatiquement dans votre navigateur ! 🌐

### Spécifier un chemin de sortie personnalisé

```powershell
.\Invoke-SecurityAudit.ps1 -OutputHtml "C:\Rapports\audit-2026.html"
```

**Résultat dans le terminal :**
=== Audit de sécurité Windows ===
Démarrage de l'audit...
[1/6] Analyse des comptes locaux...
✅ 5 compte(s) trouvé(s)
[2/6] Analyse de la politique de mots de passe...
✅ Politique récupérée
[3/6] Analyse des ports ouverts...
✅ 27 port(s) en écoute
[4/6] Vérification de Windows Defender...
✅ Statut Defender récupéré
[5/6] Vérification des mises à jour...
✅ 0 mise(s) à jour manquante(s)
[6/6] Analyse des services...
✅ 148 service(s) actif(s)
✅ Rapport généré : ..\reports\security-audit.html
=== Audit terminé ! ===

---

## 📊 Aperçu du rapport HTML

Le rapport généré affiche :

- 📊 **7 cartes de statistiques** : comptes, ports ouverts, ports à risque, services, MAJ manquantes
- 👤 **Tableau des comptes locaux** avec statut et rôle (Admin / Standard)
- 🛡️ **Dashboard Windows Defender** : protection temps réel, antivirus, dernière MAJ
- 🌐 **Tableau des ports** avec détection automatique des ports à risque (23, 21, 445, 3389...)
- ⚙️ **Top 15 services actifs**

### Ports surveillés comme risqués

| Port | Service | Risque |
|------|---------|--------|
| 21 | FTP | Transfert non chiffré |
| 23 | Telnet | Connexion non chiffrée |
| 137-139 | NetBIOS | Exposition réseau |
| 445 | SMB | Ransomware (WannaCry...) |
| 1433 | SQL Server | Base de données exposée |
| 3389 | RDP | Accès distant exposé |

---

## 🛠️ Technologies utilisées

![PowerShell](https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge&logo=powershell&logoColor=white)
![Windows](https://img.shields.io/badge/Windows-0078D6?style=for-the-badge&logo=windows&logoColor=white)
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
![Security](https://img.shields.io/badge/Security-Audit-red?style=for-the-badge&logo=shield&logoColor=white)

---

## 🔮 Évolutions prévues

- [ ] Export du rapport en PDF
- [ ] Envoi automatique du rapport par email
- [ ] Comparaison avec un audit précédent (détection des changements)
- [ ] Intégration avec Microsoft Defender for Endpoint API
- [ ] Score de sécurité global (0-100)
- [ ] Recommandations automatiques selon les risques détectés

---

## 👤 Auteur

**Riki Kamgang**
- 📧 rikikamgang@gmail.com
- 💼 [LinkedIn](https://linkedin.com/in/rikikamgang)
- 🐙 [GitHub](https://github.com/kamgangriki)
- 🎓 Mastère 2 Architecte Système Réseau et Sécurité — PMN Paris

---

## 📄 Licence

Ce projet est sous licence MIT — libre d'utilisation et de modification.
