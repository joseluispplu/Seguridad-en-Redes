# === LAB: Insecure GUI Application — visor vulnerable COMPARTIDO ===
# App WinForms en PowerShell puro (autocontenida, sin Kali).
# OJO: el visor NO tiene un "bug". Lo INSEGURO es DEJARLO correr con privilegios
# y accesible a un usuario sin privilegios: su OpenFileDialog (boton "Examinar...")
# permite hacer BREAKOUT a una shell que HEREDA el token del proceso.
# Lo lanzan las 3 PoC; solo cambia COMO se eleva/quien lo arranca.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

$ctx = (whoami)

$form = New-Object System.Windows.Forms.Form
$form.Text = "Visor de logs corporativo  [corriendo como: $ctx]"
$form.Size = New-Object System.Drawing.Size(540, 300)
$form.StartPosition = 'CenterScreen'

$lbl = New-Object System.Windows.Forms.Label
$lbl.Text = "Selecciona un fichero de log para visualizarlo:"
$lbl.AutoSize = $true
$lbl.Location = New-Object System.Drawing.Point(15, 15)
$form.Controls.Add($lbl)

$txt = New-Object System.Windows.Forms.TextBox
$txt.Location = New-Object System.Drawing.Point(15, 45)
$txt.Size = New-Object System.Drawing.Size(390, 24)
$txt.ReadOnly = $true
$form.Controls.Add($txt)

$box = New-Object System.Windows.Forms.TextBox
$box.Location = New-Object System.Drawing.Point(15, 85)
$box.Size = New-Object System.Drawing.Size(495, 150)
$box.Multiline = $true
$box.ScrollBars = 'Vertical'
$box.ReadOnly = $true
$form.Controls.Add($box)

# --- El componente "inseguro": un OpenFileDialog comun ---
# Desde el dialogo, un usuario puede escribir "cmd.exe" en la barra de direcciones
# (o clic derecho sobre un .exe -> Abrir) y lanzar una shell con el token del visor.
$btn = New-Object System.Windows.Forms.Button
$btn.Text = "Examinar..."
$btn.Location = New-Object System.Drawing.Point(415, 44)
$btn.Size = New-Object System.Drawing.Size(95, 26)
$btn.Add_Click({
    $dlg = New-Object System.Windows.Forms.OpenFileDialog
    $dlg.Title  = "Abrir log"
    $dlg.Filter = "Logs (*.log;*.txt)|*.log;*.txt|Todos los ficheros (*.*)|*.*"
    $dlg.InitialDirectory = "C:\"
    if ($dlg.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $txt.Text = $dlg.FileName
        try { $box.Text = Get-Content -Raw -ErrorAction Stop -LiteralPath $dlg.FileName }
        catch { $box.Text = "[no se pudo leer el fichero]" }
    }
})
$form.Controls.Add($btn)

[void]$form.ShowDialog()
