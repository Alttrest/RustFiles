param([Parameter(Mandatory=$true)][string]$Payload)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
try {
    $form=New-Object Windows.Forms.Form
    $form.Text='RustFiles Kurulum'
    $form.ClientSize=New-Object Drawing.Size(560,540)
    $form.StartPosition='CenterScreen'
    $form.FormBorderStyle='FixedDialog'
    $form.MaximizeBox=$false
    $form.BackColor=[Drawing.Color]::FromArgb(245,248,252)
    $form.Font=New-Object Drawing.Font('Segoe UI',10)
    $form.Icon=[Drawing.Icon]::ExtractAssociatedIcon((Join-Path $Payload 'rustfiles.exe'))
    function Add-Label([string]$text,[int]$x,[int]$y,[int]$w,[int]$h) {
        $c=New-Object Windows.Forms.Label
        $c.Text=$text;$c.SetBounds($x,$y,$w,$h);$form.Controls.Add($c);return $c
    }
    $head=Add-Label 'RustFiles' 24 16 510 42
    $head.Font=New-Object Drawing.Font('Segoe UI',22,[Drawing.FontStyle]::Bold)
    $head.ForeColor=[Drawing.Color]::FromArgb(27,78,145)
    Add-Label 'Windows için dosya yöneticisi' 26 60 510 25 | Out-Null
    Add-Label 'Kurulum klasörü' 26 108 510 24 | Out-Null
    $folder=New-Object Windows.Forms.TextBox
    $folder.SetBounds(26,136,400,28)
    $folder.Text=Join-Path $env:LOCALAPPDATA 'Programs\RustFiles'
    $form.Controls.Add($folder)
    $browse=New-Object Windows.Forms.Button
    $browse.Text='Gözat';$browse.SetBounds(436,134,96,32);$form.Controls.Add($browse)
    $browse.Add_Click({
        $d=New-Object Windows.Forms.FolderBrowserDialog
        $d.SelectedPath=$folder.Text
        if($d.ShowDialog() -eq 'OK'){$folder.Text=$d.SelectedPath}
        $d.Dispose()
    })
    $shortcut=New-Object Windows.Forms.CheckBox
    $shortcut.Text='Masaüstü kısayolu oluştur';$shortcut.Checked=$true
    $shortcut.SetBounds(26,186,500,28);$form.Controls.Add($shortcut)
    $launch=New-Object Windows.Forms.CheckBox
    $launch.Text='Kurulumdan sonra aç';$launch.Checked=$true
    $launch.SetBounds(26,216,500,28);$form.Controls.Add($launch)
    Add-Label 'AGPL-3.0 • Kaynak kodu ve lisanslar kuruluma dahildir.' 26 258 505 25 | Out-Null
    $install=New-Object Windows.Forms.Button
    $install.Text='Kur';$install.SetBounds(408,294,124,36)
    $install.BackColor=[Drawing.Color]::FromArgb(31,105,192)
    $install.ForeColor=[Drawing.Color]::White;$install.FlatStyle='Flat'
    $install.DialogResult=[Windows.Forms.DialogResult]::OK
    $form.Controls.Add($install);$form.AcceptButton=$install
    if($form.ShowDialog() -ne 'OK'){exit 0}
    if([string]::IsNullOrWhiteSpace($folder.Text)){throw 'Kurulum klasörü boş olamaz.'}
    $dir=[IO.Path]::GetFullPath($folder.Text)
    $exe=Join-Path $dir 'rustfiles.exe'
    $files=@('rustfiles.exe','RustFiles-source.zip','LICENSE','NOTICE','THIRD_PARTY_LICENSES.md','THIRD_PARTY_NOTICES.md')
    if((Test-Path -LiteralPath $exe) -and -not (Test-Path -LiteralPath (Join-Path $dir 'RustFiles-source.zip'))){
        throw 'Bu klasörde başka bir rustfiles.exe var. Farklı klasör seçin.'
    }
    $running=Get-Process rustfiles -ErrorAction SilentlyContinue | Where-Object {try {$_.Path -eq $exe} catch {$false}}
    if($running){throw 'Güncellemeden önce RustFiles uygulamasını kapatın.'}
    [IO.Directory]::CreateDirectory($dir) | Out-Null
    $progress=New-Object Windows.Forms.Form
    $progress.Text='RustFiles kuruluyor'
    $progress.ClientSize=New-Object Drawing.Size(520,215)
    $progress.StartPosition='CenterScreen'
    $progress.FormBorderStyle='FixedDialog'
    $preview=New-Object Windows.Forms.PictureBox
    $preview.SetBounds(12,8,496,152)
    $preview.SizeMode='Zoom'
    $preview.Image=[Drawing.Image]::FromFile((Join-Path $Payload 'gallery.png'))
    $progress.Controls.Add($preview)
    $bar=New-Object Windows.Forms.ProgressBar
    $bar.SetBounds(12,180,496,20)
    $progress.Controls.Add($bar)
    $progress.Show()
    $i=0
    foreach($name in $files){Copy-Item -LiteralPath (Join-Path $Payload $name) -Destination (Join-Path $dir $name) -Force
        $i++; $bar.Value=[int](100*$i/$files.Count)
        [Windows.Forms.Application]::DoEvents()
    }
    $progress.Close();$progress.Dispose()
    if($shortcut.Checked){
        $ws=New-Object -ComObject WScript.Shell
        $link=$ws.CreateShortcut((Join-Path ([Environment]::GetFolderPath('DesktopDirectory')) 'RustFiles.lnk'))
        $link.TargetPath=$exe;$link.WorkingDirectory=$dir;$link.Save()
    }
    if($launch.Checked){Start-Process -FilePath $exe -WorkingDirectory $dir}
    [Windows.Forms.MessageBox]::Show('RustFiles kuruldu.','RustFiles') | Out-Null
} catch {
    [Windows.Forms.MessageBox]::Show($_.Exception.Message,'RustFiles Kurulum') | Out-Null
    exit 1
}
