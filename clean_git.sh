#!/bin/bash

echo ">>> Limpiando los últimos 20 commits..."

# Inicia rebase interactivo automatizado en los últimos 20 commits
git rebase -i --root --autosquash --autostash HEAD~20 << 'EOF'
EOF

# Bucle: en cada commit editado, quitar ios/ y macos/, enmendar y continuar
while [ -f ".git/rebase-apply" ] || [ -f ".git/rebase-merge" ]; do
    echo ">>> Modificando commit..."

    # Eliminar las carpetas de los commits (pero NO localmente)
    git rm -r --cached ios 2>/dev/null
    git rm -r --cached macos 2>/dev/null

    # Enmendar commit
    git commit --amend --no-edit

    # Continuar rebase
    git rebase --continue || break
done

echo ">>> Proceso completado. Ahora sube los cambios con:"
echo "git push --force origin <tu-rama>"