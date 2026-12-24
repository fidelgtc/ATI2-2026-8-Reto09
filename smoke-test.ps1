$deadline = (Get-Date).AddMinutes(4)
$expected = 'Hello from port: 8001'
do {
    try {
        $response = Invoke-RestMethod -Uri 'http://127.0.0.1:7000/greeting-service/greet' -TimeoutSec 5 -ErrorAction Stop
        if ($response -ceq $expected) {
            Write-Output $response
            return
        }
        $lastResult = "Respuesta inesperada: $response"
    } catch {
        $lastResult = $_.Exception.Message
    }
    Start-Sleep -Seconds 3
} while ((Get-Date) -lt $deadline)
throw "El gateway no devolvió el saludo esperado. $lastResult"
