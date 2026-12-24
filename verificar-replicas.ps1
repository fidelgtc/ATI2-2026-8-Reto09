param([ValidateRange(1,10)][int]$Replicas = 3)
$ErrorActionPreference = 'Stop'
$deadline = (Get-Date).AddMinutes(4)
$url = 'http://localhost:7000/greeting-service/greet'
$registry = 'http://localhost:8761/eureka/apps/GREETING-MICROSERVICE'
do {
    try {
        $app = Invoke-RestMethod $registry -Headers @{Accept='application/json'} -TimeoutSec 5
        $up = @($app.application.instance | Where-Object status -eq 'UP')
        if ($up.Count -ne $Replicas) { throw "Eureka: $($up.Count) de $Replicas disponibles" }
        $results = foreach ($i in 1..(3 * $Replicas)) {
            $r = Invoke-WebRequest -UseBasicParsing -Uri $url -TimeoutSec 5
            $id = [string]($r.Headers['X-Instance-Id'] -join '')
            if ($r.StatusCode -ne 200 -or $r.Content -cne 'Hello from port: 8001' -or !$id) {
                throw 'Respuesta incorrecta o sin X-Instance-Id'
            }
            [pscustomobject]@{Numero=$i; HTTP=$r.StatusCode; Instancia=$id; Saludo=$r.Content}
        }
        $ids = @($results.Instancia | Sort-Object -Unique)
        if ($ids.Count -ne $Replicas) { throw "Gateway: $($ids.Count) de $Replicas responden" }
        if (Compare-Object @($up.instanceId) $ids) { throw "Los IDs no coinciden con Eureka" }
        "Eureka: $($up.Count) UP"
        "GET $url"
        $results | Format-Table -AutoSize | Out-String
        "Instancias distintas: $($ids.Count)"
        return
    } catch {
        $lastResult = $_.Exception.Message
        Start-Sleep -Seconds 3
    }
} while ((Get-Date) -lt $deadline)
throw "Fallo al verificar las replicas. $lastResult"
