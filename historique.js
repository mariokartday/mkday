// ✅ Coloration automatique des pourcentages ET des fractions + Traits de séparation
document.addEventListener('DOMContentLoaded', function() {
    // Fonction pour calculer le pourcentage d'une fraction
    function calculerPourcentage(texte) {
        if (texte.includes('%')) {
            return parseInt(texte.replace('%', ''));
        }
        
        if (texte.includes('/')) {
            const parts = texte.split('/');
            const numerateur = parseInt(parts[0]);
            const denominateur = parseInt(parts[1]);
            
            if (denominateur === 0) return 0;
            return Math.round((numerateur / denominateur) * 100);
        }
        
        return null;
    }
    
    // Fonction pour appliquer la couleur selon le pourcentage
    function appliquerCouleur(cell, pourcentage) {
        if (pourcentage === null) return;
        
        if (pourcentage === 100) {
            cell.style.color = '#FFD700';
            cell.style.fontWeight = 'bold';
        } else if (pourcentage > 50) {
            cell.style.color = '#007bff';
        } else if (pourcentage < 50) {
            cell.style.color = '#dc3545';
        } else if (pourcentage === 50) {
            cell.style.color = '#000';
        }
    }
    
    // Colorer les pourcentages
    const percentageCells = document.querySelectorAll('.percentage');
    percentageCells.forEach(cell => {
        const texte = cell.textContent.trim();
        const pourcentage = calculerPourcentage(texte);
        appliquerCouleur(cell, pourcentage);
    });
    
    // Colorer les fractions
    const fractionCells = document.querySelectorAll('.fraction');
    fractionCells.forEach(cell => {
        const texte = cell.textContent.trim();
        const pourcentage = calculerPourcentage(texte);
        appliquerCouleur(cell, pourcentage);
    });
    
    // ✅ Ajouter automatiquement les traits de séparation
    const rows = document.querySelectorAll('.historique-table tbody tr');
    const totalRows = rows.length;
    
    if (totalRows >= 3) {
        // Trait bleu après le 3ème (podium)
        rows[2].style.borderBottom = '3px solid #007bff';
    }
    
    if (totalRows >= 3) {
        // ✅ Trait rouge avant les 3 derniers (nombre de joueurs - 2)
        const indexTraitRouge = totalRows - 3;
        if (indexTraitRouge > 2) { // S'assurer qu'il y a au moins 4 joueurs
            rows[indexTraitRouge].style.borderTop = '3px solid #dc3545';
        }
    }
});
