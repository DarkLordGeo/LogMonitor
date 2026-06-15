# LogMonitor — Windows 11 Service Starter Script

# Set script directory as active location
$PSScriptRoot = Split-Path -Parent -Path $MyInvocation.MyCommand.Definition
Set-Location $PSScriptRoot

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " Starting LogMonitor Security Logging & Dashboard System" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. PostgreSQL Database Setup
Write-Host "`n[1/4] Checking PostgreSQL database status..." -ForegroundColor Green
if (Get-Command docker -ErrorAction SilentlyContinue) {
    Write-Host "Docker found. Starting PostgreSQL container using Docker Compose..." -ForegroundColor DarkYellow
    docker compose up -d
    if ($LASTEXITCODE -eq 0) {
        Write-Host "Database container is starting/running." -ForegroundColor Cyan
    } else {
        Write-Host "Docker compose failed. Please ensure Docker Desktop is running." -ForegroundColor Red
    }
} else {
    Write-Host "Docker not found. Assumes PostgreSQL is installed natively and running on port 5432." -ForegroundColor Yellow
}

# Wait for DB to initialize
Write-Host "Waiting 3 seconds for database initialization..." -ForegroundColor Gray
Start-Sleep -Seconds 3

# 2. Launch Backend API
Write-Host "`n[2/4] Launching ASP.NET Core Backend API..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "dotnet run --project src/LogMonitor.API"
Write-Host "  -> Backend starting in a separate terminal. (URL: http://localhost:5000)" -ForegroundColor Gray

# 3. Launch Frontend Dashboard
Write-Host "`n[3/4] Launching React Frontend Dashboard..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd frontend; npm start"
Write-Host "  -> Frontend starting in a separate terminal. (URL: http://localhost:3000)" -ForegroundColor Gray

# 4. Launch Log Agent
Write-Host "`n[4/4] Launching Log Agent (Simulation Mode)..." -ForegroundColor Green
Start-Process powershell -ArgumentList "-NoExit", "-Command", "dotnet run --project src/LogMonitor.Agent -- --simulate"
Write-Host "  -> Log Agent running in a separate terminal." -ForegroundColor Gray

Write-Host "`n==========================================================" -ForegroundColor Cyan
Write-Host "All components launched successfully in separate windows!" -ForegroundColor Cyan
Write-Host "To stop the system, close the spawned terminal windows." -ForegroundColor Yellow
Write-Host "==========================================================" -ForegroundColor Cyan
