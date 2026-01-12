# Script de configuración de DevOps para Visual Studio Code (Windows)
# Este script configura Husky, lint-staged y hooks de Git

Write-Host "🚀 Iniciando configuración de DevOps..." -ForegroundColor Cyan
Write-Host ""

# Verificar si existe package.json
if (-Not (Test-Path "package.json")) {
    Write-Host "❌ Error: No se encontró package.json en el directorio actual" -ForegroundColor Red
    Write-Host "Por favor, ejecuta este script desde la raíz de tu proyecto" -ForegroundColor Yellow
    exit 1
}

# 1. Instalar dependencias de desarrollo
Write-Host "📦 Instalando herramientas de DevOps..." -ForegroundColor Green
npm install --save-dev husky lint-staged @commitlint/cli @commitlint/config-conventional

# 2. Inicializar Husky
Write-Host ""
Write-Host "🐕 Inicializando Husky..." -ForegroundColor Green
npx husky init

# 3. Crear directorio de hooks si no existe
if (-Not (Test-Path ".husky")) {
    New-Item -ItemType Directory -Path ".husky" -Force | Out-Null
}

# 4. Configurar pre-commit hook
Write-Host ""
Write-Host "⚙️  Configurando pre-commit hook..." -ForegroundColor Green
@"
#!/usr/bin/env sh
. "`$(dirname -- "`$0")/_/husky.sh"

echo "🔍 Ejecutando validaciones pre-commit..."
npx lint-staged
"@ | Out-File -FilePath ".husky/pre-commit" -Encoding UTF8 -NoNewline

# 5. Configurar commit-msg hook
Write-Host ""
Write-Host "📝 Configurando commit-msg hook..." -ForegroundColor Green
@"
#!/usr/bin/env sh
. "`$(dirname -- "`$0")/_/husky.sh"

npx --no -- commitlint --edit `${1}
"@ | Out-File -FilePath ".husky/commit-msg" -Encoding UTF8 -NoNewline

# 6. Crear configuración de lint-staged
Write-Host ""
Write-Host "✨ Configurando lint-staged..." -ForegroundColor Green
@"
{
  "*.{js,jsx,ts,tsx}": [
    "eslint --fix",
    "prettier --write"
  ],
  "*.{json,md,yml,yaml}": [
    "prettier --write"
  ],
  "*.{css,scss}": [
    "prettier --write"
  ]
}
"@ | Out-File -FilePath ".lintstagedrc.json" -Encoding UTF8

# 7. Crear configuración de commitlint
Write-Host ""
Write-Host "📋 Configurando commitlint..." -ForegroundColor Green
@"
module.exports = {
  extends: ['@commitlint/config-conventional'],
  rules: {
    'type-enum': [
      2,
      'always',
      [
        'feat',     // Nueva funcionalidad
        'fix',      // Corrección de bug
        'docs',     // Documentación
        'style',    // Formato, sin cambios de código
        'refactor', // Refactorización
        'perf',     // Mejora de rendimiento
        'test',     // Añadir o corregir tests
        'chore',    // Mantenimiento
        'ci',       // Cambios en CI/CD
        'build',    // Cambios en build
        'revert'    // Revertir commit
      ]
    ],
    'subject-case': [0]
  }
};
"@ | Out-File -FilePath "commitlint.config.js" -Encoding UTF8

# 8. Actualizar package.json con scripts adicionales
Write-Host ""
Write-Host "📄 Actualizando package.json..." -ForegroundColor Green

$packageJson = Get-Content "package.json" -Raw | ConvertFrom-Json

# Asegurar que existe el objeto scripts
if (-Not $packageJson.scripts) {
    $packageJson | Add-Member -MemberType NoteProperty -Name "scripts" -Value @{}
}

# Agregar scripts si no existen
$scriptsToAdd = @{
    'prepare' = 'husky'
    'lint:staged' = 'lint-staged'
    'format' = 'prettier --write "**/*.{js,jsx,ts,tsx,json,md,yml,yaml,css,scss}"'
    'format:check' = 'prettier --check "**/*.{js,jsx,ts,tsx,json,md,yml,yaml,css,scss}"'
}

foreach ($script in $scriptsToAdd.GetEnumerator()) {
    if (-Not $packageJson.scripts.PSObject.Properties[$script.Key]) {
        $packageJson.scripts | Add-Member -MemberType NoteProperty -Name $script.Key -Value $script.Value -Force
    }
}

# Guardar package.json actualizado
$packageJson | ConvertTo-Json -Depth 100 | Out-File -FilePath "package.json" -Encoding UTF8
Write-Host "✅ Scripts agregados a package.json" -ForegroundColor Green

# 9. Crear archivo .prettierrc si no existe
if (-Not (Test-Path ".prettierrc") -and -Not (Test-Path ".prettierrc.json")) {
    Write-Host ""
    Write-Host "🎨 Creando configuración de Prettier..." -ForegroundColor Green
    @"
{
  "semi": true,
  "trailingComma": "es5",
  "singleQuote": true,
  "printWidth": 100,
  "tabWidth": 2,
  "useTabs": false,
  "arrowParens": "avoid",
  "endOfLine": "lf"
}
"@ | Out-File -FilePath ".prettierrc.json" -Encoding UTF8
}

# 10. Crear archivo .prettierignore si no existe
if (-Not (Test-Path ".prettierignore")) {
    Write-Host ""
    Write-Host "🚫 Creando .prettierignore..." -ForegroundColor Green
    @"
node_modules
.next
out
build
dist
coverage
.husky
*.min.js
*.min.css
package-lock.json
yarn.lock
pnpm-lock.yaml
"@ | Out-File -FilePath ".prettierignore" -Encoding UTF8
}

# 11. Instalar Prettier si no está instalado
Write-Host ""
Write-Host "🎨 Verificando Prettier..." -ForegroundColor Green
$prettierInstalled = npm list prettier --depth=0 2>&1
if ($LASTEXITCODE -ne 0) {
    npm install --save-dev prettier
}

Write-Host ""
Write-Host "✅ ¡Configuración completada exitosamente!" -ForegroundColor Green
Write-Host ""
Write-Host "📚 Próximos pasos:" -ForegroundColor Cyan
Write-Host "  1. Revisa los archivos generados (.husky/, commitlint.config.js, etc.)"
Write-Host "  2. Personaliza las configuraciones según tus necesidades"
Write-Host "  3. Haz tu primer commit siguiendo el formato convencional:"
Write-Host "     Ejemplo: 'feat: agregar nueva funcionalidad'"
Write-Host ""
Write-Host "📖 Formatos de commit válidos:" -ForegroundColor Cyan
Write-Host "  - feat: Nueva funcionalidad"
Write-Host "  - fix: Corrección de bug"
Write-Host "  - docs: Cambios en documentación"
Write-Host "  - style: Cambios de formato"
Write-Host "  - refactor: Refactorización de código"
Write-Host "  - test: Agregar o modificar tests"
Write-Host "  - chore: Tareas de mantenimiento"
Write-Host ""
Write-Host "🔍 Para probar la configuración:" -ForegroundColor Cyan
Write-Host "  git add ."
Write-Host "  git commit -m 'chore: configurar devops tools'"
Write-Host ""
