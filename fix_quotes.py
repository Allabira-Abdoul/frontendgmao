import os

fixes = [
    "Dernière mise à jour : à l'instant",
    "Services d'authentification",
    "Base de données d'équipements",
    "S'identifier",
    "Équipement: Unité d'emballage B"
]

def fix_dart_files(directory):
    for root, _, files in os.walk(directory):
        for file in files:
            if file.endswith('.dart'):
                filepath = os.path.join(root, file)
                with open(filepath, 'r', encoding='utf-8') as f:
                    content = f.read()
                
                original_content = content
                
                for broken in fixes:
                    # Look for the broken single-quoted version
                    broken_str = "'" + broken + "'"
                    # Replace with the double-quoted version
                    fixed_str = '"' + broken + '"'
                    content = content.replace(broken_str, fixed_str)
                
                if content != original_content:
                    with open(filepath, 'w', encoding='utf-8') as f:
                        f.write(content)
                    print(f"Fixed: {filepath}")

if __name__ == "__main__":
    fix_dart_files("lib")
