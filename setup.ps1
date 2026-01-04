# ========================================
# Django E-Commerce Quick Setup Script (PowerShell)
# ========================================

$ErrorActionPreference = "Stop"

Write-Host "🚀 Starting Django E-Commerce Backend Setup..." -ForegroundColor Cyan
Write-Host ""

# Check if Docker is installed
try {
    docker --version | Out-Null
    Write-Host "✅ Docker is installed" -ForegroundColor Green
}
catch {
    Write-Host "❌ Docker is not installed. Please install Docker Desktop first." -ForegroundColor Red
    exit 1
}

# Check if Docker Compose is installed
try {
    docker-compose --version | Out-Null
    Write-Host "✅ Docker Compose is installed" -ForegroundColor Green
}
catch {
    Write-Host "❌ Docker Compose is not installed." -ForegroundColor Red
    exit 1
}

Write-Host ""

# Check if .env exists
if (-not (Test-Path .env)) {
    Write-Host "⚠️  .env file not found. Creating from .env.example..." -ForegroundColor Yellow
    Copy-Item .env.example .env
    Write-Host "✅ .env file created" -ForegroundColor Green
    Write-Host ""
    Write-Host "⚠️  IMPORTANT: Please edit .env file with your actual values!" -ForegroundColor Yellow
    Write-Host "   Required changes:"
    Write-Host "   - SECRET_KEY"
    Write-Host "   - POSTGRES_PASSWORD"
    Write-Host "   - REDIS_PASSWORD"
    Write-Host "   - ALLOWED_HOSTS"
    Write-Host "   - Payment gateway credentials (if needed)"
    Write-Host ""
    Read-Host "Press Enter after editing .env file to continue"
}

Write-Host ""
Write-Host "📦 Step 1: Building Docker images..." -ForegroundColor Cyan
docker-compose build

Write-Host ""
Write-Host "🚀 Step 2: Starting services..." -ForegroundColor Cyan
docker-compose up -d

Write-Host ""
Write-Host "⏳ Step 3: Waiting for services to be ready (30 seconds)..." -ForegroundColor Cyan
Start-Sleep -Seconds 30

Write-Host ""
Write-Host "📊 Step 4: Checking service health..." -ForegroundColor Cyan
docker-compose ps

Write-Host ""
Write-Host "🗄️  Step 5: Running database migrations..." -ForegroundColor Cyan
docker-compose exec web python manage.py migrate

Write-Host ""
Write-Host "📁 Step 6: Collecting static files..." -ForegroundColor Cyan
docker-compose exec web python manage.py collectstatic --noinput

Write-Host ""
Write-Host "👤 Step 7: Creating superuser..." -ForegroundColor Cyan
Write-Host "   You'll be prompted to create an admin account." -ForegroundColor Yellow
docker-compose exec web python manage.py createsuperuser

Write-Host ""
Write-Host "🧪 Step 8: Testing cache connection..." -ForegroundColor Cyan
docker-compose exec web python manage.py shell -c @"
from django.core.cache import cache
cache.set('test_key', 'test_value', 60)
result = cache.get('test_key')
print('Cache test:', 'PASSED' if result == 'test_value' else 'FAILED')
"@

Write-Host ""
Write-Host "✅ Step 9: Generating OpenAPI schema..." -ForegroundColor Cyan
docker-compose exec web python manage.py spectacular --file swagger.yaml
docker-compose exec web python manage.py spectacular --format openapi-json --file swagger.json

Write-Host ""
Write-Host "╔═══════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║                    🎉 SETUP COMPLETE! 🎉                  ║" -ForegroundColor Green
Write-Host "╚═══════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "📍 Access your application at:" -ForegroundColor Cyan
Write-Host ""
Write-Host "   🌐 Swagger UI:    " -NoNewline
Write-Host "http://localhost:8000/api/docs/" -ForegroundColor Green
Write-Host "   📚 ReDoc:         " -NoNewline
Write-Host "http://localhost:8000/api/redoc/" -ForegroundColor Green
Write-Host "   ⚙️  Admin Panel:   " -NoNewline
Write-Host "http://localhost:8000/admin/" -ForegroundColor Green
Write-Host "   🔌 API Root:      " -NoNewline
Write-Host "http://localhost:8000/api/" -ForegroundColor Green
Write-Host ""
Write-Host "📋 Useful commands:" -ForegroundColor Cyan
Write-Host ""
Write-Host "   View logs:        docker-compose logs -f"
Write-Host "   Stop services:    docker-compose down"
Write-Host "   Restart:          docker-compose restart"
Write-Host "   Django shell:     docker-compose exec web python manage.py shell"
Write-Host ""
Write-Host "📖 For more information, see:" -ForegroundColor Cyan
Write-Host "   - PRODUCTION_SETUP.md"
Write-Host "   - API_DOCUMENTATION.md"
Write-Host "   - DOCKER_DEPLOYMENT.md"
Write-Host ""
Write-Host "Happy coding! 🚀" -ForegroundColor Green
