import os
import re

# Dictionary of English to French translations
translations = {
    # Navigation & General
    "Dashboard": "Tableau de bord",
    "Home": "Accueil",
    "Assets": "Équipements",
    "Asset Inventory": "Inventaire des équipements",
    "Work Orders": "Bons de travail",
    "Orders": "Bons",
    "Insights": "Analyses",
    "User Management": "Gestion des utilisateurs",
    "System Audit": "Audit système",
    "Support": "Support",
    "Settings": "Paramètres",
    "Logout": "Se déconnecter",
    "Login": "Se connecter",
    "Confirm Logout": "Confirmer la déconnexion",
    "Are you sure you want to log out of your account?": "Êtes-vous sûr de vouloir vous déconnecter de votre compte ?",
    "Cancel": "Annuler",
    "SkyOps CMMS": "GMAO SkyOps",
    "SkyOps Terminal A": "Terminal A SkyOps",
    "New Work Order": "Nouveau bon de travail",
    "ADMINISTRATION": "ADMINISTRATION",
    
    # Dashboard
    "Executive Overview": "Aperçu exécutif",
    "Real-time terminal operations and predictive insights.": "Opérations du terminal en temps réel.",
    "Last updated: Just now": "Dernière mise à jour : à l'instant",
    "SYSTEM AVAILABILITY": "DISPONIBILITÉ SYSTÈME",
    "Target 99.9%": "Cible 99,9%",
    "MEAN TIME BETWEEN FAILURES": "TEMPS MOYEN ENTRE PANNES",
    "MEAN TIME TO REPAIR": "TEMPS MOYEN DE RÉPARATION",
    "ACTIVE ASSETS": "ÉQUIPEMENTS ACTIFS",
    "OPEN WORK ORDERS": "BONS DE TRAVAIL OUVERTS",
    "High Priority": "Haute priorité",
    "Pending Alerts": "Alertes en attente",
    "2 NEW": "2 NOUVELLES",
    "Recent Activity": "Activité récente",
    "API SERVICES HEALTH": "SANTÉ DES SERVICES API",
    "Auth Services": "Services d'authentification",
    "Asset Database": "Base de données d'équipements",
    "Maintenance API": "API de maintenance",
    "Scan Asset": "Scanner équip.",
    "New Work": "Nouv. Travail",
    "Report": "Signaler",
    "Operational Status: Normal": "Statut Opérationnel : Normal",
    
    # Enums / Dropdown text (UI only)
    "Preventive": "Préventif",
    "Corrective": "Correctif",
    "Curative": "Curatif",
    "Systematic": "Systématique",
    "Conditional": "Conditionnel",
    
    # Work Orders
    "In Progress": "En cours",
    "Pending": "En attente",
    "Completed": "Terminé",
    "Cancelled": "Annulé",
    "Create Work Order": "Créer un bon de travail",
    "Edit Work Order": "Modifier le bon de travail",
    "Description": "Description",
    "Title": "Titre",
    "Status": "Statut",
    "Priority": "Priorité",
    "Save": "Enregistrer",
    "Delete": "Supprimer",
    "Are you sure you want to delete this work order?": "Êtes-vous sûr de vouloir supprimer ce bon de travail ?",
    
    # Assets
    "Add Asset": "Ajouter équipement",
    "Edit Asset": "Modifier équipement",
    "Serial Number": "Numéro de série",
    "Manufacturer": "Fabricant",
    "Model": "Modèle",
    "Installation Date": "Date d'installation",
    "Location": "Emplacement",
    
    # Common
    "Search...": "Rechercher...",
    "No data available": "Aucune donnée disponible",
    "Error": "Erreur",
    "Success": "Succès",
    "Email": "E-mail",
    "Password": "Mot de passe",
    "Sign In": "S'identifier",
    "Welcome back": "Bon retour",
    "Please login to your account": "Veuillez vous connecter à votre compte",
    "Invalid credentials": "Identifiants invalides",
    "All rights reserved": "Tous droits réservés",
    
    # Other Dashboard items
    "Hydraulic Pressure Drop Detected": "Baisse de pression hydraulique détectée",
    "Asset: Conveyor Motor A": "Équipement: Moteur de convoyeur A",
    "Scheduled Lubrication": "Lubrification programmée",
    "Asset: Packaging Unit B": "Équipement: Unité d'emballage B",
    "Filter Replacement": "Remplacement de filtre",
    "Completed by Tech-04": "Terminé par Tech-04",
    "System Calibration": "Calibration système",
    "In progress by Tech-02": "En cours par Tech-02",
    "Hello, Tech": "Bonjour, Tech",
    "Terminal A - Zone 3": "Terminal A - Zone 3",
}

def translate_dart_files(directory):
    for root, _, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                filepath = os.path.join(root, file)
                with open(filepath, 'r', encoding='utf-8') as f:
                    content = f.read()
                
                original_content = content
                
                for eng, fr in translations.items():
                    pattern_single = r"'" + re.escape(eng) + r"'"
                    pattern_double = r'"' + re.escape(eng) + r'"'
                    
                    content = re.sub(pattern_single, f"'{fr}'", content)
                    content = re.sub(pattern_double, f'"{fr}"', content)
                
                if content != original_content:
                    with open(filepath, 'w', encoding='utf-8') as f:
                        f.write(content)
                    print(f"Translated: {filepath}")

if __name__ == "__main__":
    translate_dart_files("lib")
