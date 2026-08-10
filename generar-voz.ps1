Add-Type -AssemblyName System.Speech
$synth = New-Object System.Speech.Synthesis.SpeechSynthesizer
$synth.Rate = -2
$synth.Volume = 100

# Listar voces disponibles
$voces = $synth.GetInstalledVoices() | ForEach-Object { $_.VoiceInfo.Name }
Write-Host "Voces disponibles:"
$voces | ForEach-Object { Write-Host "  - $_" }

# Usar voz en espanol si disponible
$vozEspanol = $voces | Where-Object { $_ -like "*Spanish*" }
if ($vozEspanol) {
    $synth.SelectVoice($vozEspanol)
    Write-Host "Usando voz: $vozEspanol"
} else {
    $synth.SelectVoice($voces[0])
    Write-Host "Usando voz por defecto: $($voces[0])"
}

# SetOutputToWaveFile produce WAV automaticamente
$synth.SetOutputToWaveFile("C:\Users\adria\Documents\Gastovoz\grabacion-voz.wav")

$texto = "Gasto quince euros en alimentacion con tarjeta de credito el diez de agosto"
$synth.Speak($texto)
$synth.Dispose()

# Verificar archivo creado
$ruta = "C:\Users\adria\Documents\Gastovoz\grabacion-voz.wav"
if (Test-Path $ruta) {
    $tamano = (Get-Item $ruta).Length
    Write-Host "Archivo WAV generado: $tamano bytes"
} else {
    Write-Host "ERROR: No se genero el archivo WAV"
    exit 1
}
