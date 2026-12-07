# Weekly Tasks Backend - Local Development
# Run Spring Boot application with Maven

Write-Host "Starting Weekly Tasks Backend (Local Development)..." -ForegroundColor Green
Write-Host ""

# Navigate to backend directory
Set-Location $PSScriptRoot

# Load environment variables from .env file
if (Test-Path ".env") {
    Write-Host "Loading environment variables from .env..." -ForegroundColor Cyan
    Get-Content ".env" | ForEach-Object {
        if ($_ -match '^([^#][^=]+)=(.*)$') {
            $name = $matches[1].Trim()
            $value = $matches[2].Trim()
            if ($value.StartsWith('"') -and $value.EndsWith('"')) {
                $value = $value.Substring(1, $value.Length - 2)
            }
            Set-Item -Path "env:$name" -Value $value
            Write-Host "  - $name" -ForegroundColor Green
        }
    }
    Write-Host ""
}
else {
    Write-Host "WARNING: .env file not found! Copy .env.example to .env and configure your credentials." -ForegroundColor Yellow
    Write-Host ""
    exit 1
}

Write-Host "Configuration:" -ForegroundColor Yellow
Write-Host "  - Port: $env:PORT"
Write-Host "  - Database: $($env:DATASOURCE_URL -replace 'jdbc:mysql://', '' -replace '\?.*', '')"
Write-Host "  - CORS: $env:CORS_ALLOWED_ORIGINS"
Write-Host ""
Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Cyan
Write-Host ""

# Local defaults: everything on the console, SQL visible (production keeps WARN and no SQL)
if (-not $env:LOG_CONSOLE_THRESHOLD) { $env:LOG_CONSOLE_THRESHOLD = "DEBUG" }
if (-not $env:APP_LOG_LEVEL) { $env:APP_LOG_LEVEL = "DEBUG" }
if (-not $env:JPA_SHOW_SQL) { $env:JPA_SHOW_SQL = "true" }

# Run Maven Spring Boot
mvn spring-boot:run
