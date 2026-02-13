import os
import re

# Configuration
SQL_DIR = r'Scripts sql'
OUTPUT_FILE = 'DOCUMENTATION.md'

def parse_sql_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        lines = f.readlines()

    docs = []
    current_comment = []
    
    # Regex pour détecter CREATE OR REPLACE PROCEDURE/FUNCTION/TRIGGER/VIEW
    create_pattern = re.compile(r'CREATE\s+OR\s+REPLACE\s+(PROCEDURE|FUNCTION|TRIGGER|VIEW)\s+(\w+)', re.IGNORECASE)

    for i, line in enumerate(lines):
        line = line.strip()
        
        # 1. Si c'est un commentaire, on l'accumule
        if line.startswith('--'):
            comment_text = line.lstrip('-').strip()
            # On ignore les lignes de séparation purement décoratives
            if comment_text and not comment_text.startswith('='): 
                current_comment.append(comment_text)
        
        # 2. Si c'est une définition d'objet
        elif create_pattern.match(line):
            match = create_pattern.match(line)
            obj_type = match.group(1).upper()
            obj_name = match.group(2).upper()
            
            # On associe le commentaire accumulé
            description = " ".join(current_comment) if current_comment else "Pas de description."
            
            docs.append({
                'type': obj_type,
                'name': obj_name,
                'description': description,
                'file': os.path.basename(filepath)
            })
            current_comment = [] # Reset après utilisation
            
        # 3. Si ligne vide ou PROMPT, on ignore mais on garde le commentaire en mémoire
        # sauf si c'est du code SQL autre qu'un CREATE
        elif line and not line.startswith('PROMPT') and not line.upper().startswith('CREATE'):
             current_comment = [] # Le commentaire n'était pas lié à un CREATE

    return docs

def main():
    all_docs = []
    
    # Parcourir les fichiers SQL
    if os.path.exists(SQL_DIR):
        for filename in sorted(os.listdir(SQL_DIR)):
            if filename.endswith('.sql'):
                path = os.path.join(SQL_DIR, filename)
                try:
                    all_docs.extend(parse_sql_file(path))
                except Exception as e:
                    print(f"Erreur lecture {filename}: {e}")
    else:
        print(f"Dossier '{SQL_DIR}' introuvable.")
        return

    # Générer le Markdown
    with open(OUTPUT_FILE, 'w', encoding='utf-8') as f:
        f.write("# Documentation Technique SQL\n\n")
        f.write("> Documentation générée automatiquement à partir du code source.\n\n")
        
        # Grouper par Type pour un affichage propre
        for obj_type in ['PROCEDURE', 'FUNCTION', 'TRIGGER', 'VIEW']:
            objs = [d for d in all_docs if d['type'] == obj_type]
            if objs:
                f.write(f"## {obj_type}S\n\n")
                f.write("| Nom de l'objet | Description | Fichier Source |\n")
                f.write("| :--- | :--- | :--- |\n")
                for obj in objs:
                    desc = obj['description'].replace('|', '-') # Échapper les pipes pour le tableau MD
                    f.write(f"| **{obj['name']}** | {desc} | `{obj['file']}` |\n")
                f.write("\n")

    print(f"Succès ! Documentation générée dans {OUTPUT_FILE}")

if __name__ == "__main__":
    main()