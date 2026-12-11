# Mon planning

To-do list + docs + coffre à mots de passe, synchronisés entre PC et téléphone avec Supabase, hébergée gratuitement sur GitHub Pages et installable comme une appli (PWA).

## Fichiers

| Fichier | Rôle |
|---|---|
| `index.html` | L'appli (Vue 3 + supabase-js, tout dans un fichier) |
| `schema.sql` | Tables (tâches, docs, coffre), sécurité (RLS), temps réel et fonction `ping` |
| `.github/workflows/keepalive.yml` | Ping la base tous les 3 jours pour éviter la mise en pause |
| `manifest.json`, `sw.js`, `icon-*.png` | Pour pouvoir l'installer comme une appli |

## 1. Supabase

1. Crée un projet sur supabase.com (région Paris si dispo).
2. **SQL Editor → New query** : colle `schema.sql` et clique sur **Run**. Une seule fois : si tu le relances, il va râler parce que les policies existent déjà.
3. **Project Settings → API** : récupère la **Project URL** et la **clé publishable** (ou `anon public`).
4. Dans `index.html`, cherche `PLANNING_CONFIG` et remplis `url` et `key`.
   Cette clé peut être publique sans souci, ce sont les règles RLS qui empêchent qui que ce soit d'autre de lire tes données.

## 2. GitHub Pages

```bash
git init
git add .
git commit -m "Mon planning"
git branch -M main
git remote add origin git@github.com:Infinitium4/mon-planning.git
git push -u origin main
```

Ensuite, sur GitHub : **Settings → Pages → Source : Deploy from a branch → main / (root)**.
L'appli sera dispo sur `https://infinitium4.github.io/mon-planning/`.

## 3. Ton compte

1. Supabase → **Authentication → URL Configuration** : mets l'URL GitHub Pages dans **Site URL**.
2. Ouvre l'appli, clique sur **Créer un compte**, valide le mail et connecte-toi.
3. Supabase → **Authentication → Sign In / Providers** : désactive **Allow new users to sign up**. Comme ça, personne d'autre ne peut se créer de compte.

Ta session reste active : tu te connectes une fois par appareil.

## 4. Anti-pause (GitHub Action)

Dans le repo GitHub : **Settings → Secrets and variables → Actions → New repository secret**, deux secrets :

- `SUPABASE_URL` : la Project URL
- `SUPABASE_KEY` : la clé publishable / anon

Puis **Actions → Garder Supabase réveillé → Run workflow** pour tester (ça doit passer au vert).
L'Action ping la base tous les 3 jours, et le projet gratuit ne se met en pause qu'après 7 jours sans activité.

À savoir : GitHub désactive les Actions planifiées d'un repo sans aucun commit pendant 60 jours. Il t'envoie un mail avant, et un clic suffit pour les réactiver (ou fais un petit commit de temps en temps).

## 5. Installer comme une appli

- **PC (Chrome / Edge)** : icône « Installer » dans la barre d'adresse.
- **Android** : menu ⋮ → **Installer l'application**.
- **iPhone (Safari)** : Partager → **Sur l'écran d'accueil**.

## Coffre à mots de passe

- La première fois, tu choisis un **mot de passe maître** (10 caractères minimum). Ne le mets pas dans le coffre, et ne réutilise pas celui de ton compte.
- Tout est chiffré **dans ton navigateur** (PBKDF2 600 000 itérations, puis AES-GCM 256) avant d'être envoyé à Supabase. La base ne contient que du texte illisible, même le nom des sites.
- **Mot de passe maître oublié = coffre perdu.** Personne ne peut le récupérer, c'est le principe.
- Le coffre se reverrouille après 5 min sans activité, ou quand tu cliques sur « Verrouiller ».
- Le bouton « Générer » crée un mot de passe aléatoire de 20 caractères.

C'est un coffre fait maison : correct pour un usage perso, mais il n'a pas été audité. Pour tes comptes vraiment critiques (banque, email principal), un gestionnaire reconnu comme Bitwarden reste plus sûr.

## Sauvegarde

Le gratuit n'a pas de backup automatique. Le menu **Exporter** télécharge tout en JSON (le coffre y reste chiffré), et **Importer** le remet. Fais-en un de temps en temps.
