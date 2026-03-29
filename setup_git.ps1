Remove-Item -Recurse -Force .git -ErrorAction SilentlyContinue
Remove-Item -Force analyze_*.txt -ErrorAction SilentlyContinue

git init
git config user.name "tausif2907"
git config user.email "tausifansari2907@gmail.com"
git branch -M main

git add pubspec.yaml pubspec.lock analysis_options.yaml .gitignore .metadata
git commit -m "chore: initialize Flutter project with dependencies"

git add lib/models/task.dart lib/services/storage_service.dart
git commit -m "feat: add Task data model and SharedPreferences storage service"

git add lib/providers/task_provider.dart
git commit -m "feat: add TaskProvider with CRUD, debounced search, and draft management"

git add lib/theme/app_theme.dart
git commit -m "feat: add custom dark theme with Google Fonts (Outfit + Inter)"

git add lib/utils/text_highlight.dart
git commit -m "feat: add search term highlighting widget"

git add lib/main.dart lib/screens/
git commit -m "feat: add HomeScreen with filtered list and TaskFormScreen with draft persistence"

git add test/
git commit -m "test: add smoke test for HomeScreen rendering"

git add README.md
git commit -m "docs: add README with setup instructions, track selection, and AI usage report"

git add .
git commit -m "chore: add Flutter platform configs (android, ios, web, windows, linux, macos)"

git remote add origin https://github.com/tausif2907/flodo-task-app.git
git push -u origin main --force
