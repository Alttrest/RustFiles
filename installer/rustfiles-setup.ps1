param([Parameter(Mandatory=$true)][string]$Payload)
$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
try {
    $form=New-Object Windows.Forms.Form
    $form.Text='RustFiles Kurulum'
    $form.ClientSize=New-Object Drawing.Size(640,510)
    $form.StartPosition='CenterScreen'
    $form.FormBorderStyle='None'
    $form.BackColor=[Drawing.Color]::FromArgb(246,248,252)
    $form.Font=New-Object Drawing.Font('Segoe UI',10)
    function Round-Control($control,[int]$radius) {
        $r=$control.ClientRectangle
        if($r.Width -lt 1 -or $r.Height -lt 1){return}
        $d=$radius*2
        $path=New-Object Drawing.Drawing2D.GraphicsPath
        $path.AddArc(0,0,$d,$d,180,90)
        $path.AddArc($r.Width-$d,0,$d,$d,270,90)
        $path.AddArc($r.Width-$d,$r.Height-$d,$d,$d,0,90)
        $path.AddArc(0,$r.Height-$d,$d,$d,90,90)
        $path.CloseFigure()
        $control.Region=New-Object Drawing.Region($path)
        $path.Dispose()
    }
    Round-Control $form 18
    $header=New-Object Windows.Forms.Panel
    $header.SetBounds(0,0,640,92)
    $header.BackColor=[Drawing.Color]::FromArgb(18,34,64)
    $form.Controls.Add($header)
    $logo=New-Object Windows.Forms.PictureBox
    $logo.SetBounds(22,18,56,56)
    $logo.SizeMode='Zoom'
    $logo.Image=[Drawing.Image]::FromFile((Join-Path $Payload 'brand.png'))
    $header.Controls.Add($logo)
    $title=New-Object Windows.Forms.Label
    $title.Text='RustFiles'
    $title.Font=New-Object Drawing.Font('Segoe UI',22,[Drawing.FontStyle]::Bold)
    $title.ForeColor=[Drawing.Color]::White
    $title.SetBounds(92,10,400,42)
    $header.Controls.Add($title)
    $subtitle=New-Object Windows.Forms.Label
    $subtitle.Text='Windows için dosya yöneticisi'
    $subtitle.ForeColor=[Drawing.Color]::FromArgb(180,205,235)
    $subtitle.SetBounds(94,53,450,25)
    $header.Controls.Add($subtitle)
    $close=New-Object Windows.Forms.Button
    $close.Text=[char]0x00D7
    $close.Font=New-Object Drawing.Font('Segoe UI',17)
    $close.SetBounds(582,12,44,38)
    $close.FlatStyle='Flat'
    $close.FlatAppearance.BorderSize=0
    $close.FlatAppearance.MouseOverBackColor=[Drawing.Color]::FromArgb(190,55,70)
    $close.BackColor=$header.BackColor
    $close.ForeColor=[Drawing.Color]::White
    $close.AccessibleName='Kapat'
    $close.Add_Click({$form.Close()})
    $header.Controls.Add($close)
    $script:dragStart=$null
    $header.Add_MouseDown({param($sender,$e) if($e.Button -eq 'Left'){$script:dragStart=[Drawing.Point]::Subtract([Windows.Forms.Cursor]::Position,(New-Object Drawing.Size($form.Left,$form.Top)))}})
    $header.Add_MouseMove({if($null -ne $script:dragStart){$form.Location=[Drawing.Point]::Subtract([Windows.Forms.Cursor]::Position,(New-Object Drawing.Size($script:dragStart.X,$script:dragStart.Y)))}})
    $header.Add_MouseUp({$script:dragStart=$null})
    function Add-Label([string]$text,[int]$x,[int]$y,[int]$w,[int]$h) {
        $c=New-Object Windows.Forms.Label
        $c.Text=$text;$c.SetBounds($x,$y,$w,$h);$form.Controls.Add($c);return $c
    }
    $gallery=New-Object Windows.Forms.PictureBox
    $gallery.SetBounds(24,106,592,181)
    $gallery.SizeMode='Zoom'
    $gallery.Image=[Drawing.Image]::FromFile((Join-Path $Payload 'gallery.png'))
    $form.Controls.Add($gallery)
    Add-Label 'Kurulum klasörü' 26 299 550 24 | Out-Null
    $folder=New-Object Windows.Forms.TextBox
    $folder.SetBounds(26,326,474,28)
    $folder.Text=Join-Path $env:LOCALAPPDATA 'Programs\RustFiles'
    $form.Controls.Add($folder)
    $browse=New-Object Windows.Forms.Button
    $browse.Text='Gözat';$browse.SetBounds(512,322,104,34)
    $browse.FlatStyle='Flat';$form.Controls.Add($browse)
    $browse.Add_Click({
        $d=New-Object Windows.Forms.FolderBrowserDialog
        $d.SelectedPath=$folder.Text
        if($d.ShowDialog() -eq 'OK'){$folder.Text=$d.SelectedPath}
        $d.Dispose()
    })
    $shortcut=New-Object Windows.Forms.CheckBox
    $shortcut.Text='Masaüstü kısayolu oluştur';$shortcut.Checked=$true
    $shortcut.SetBounds(26,366,550,27);$form.Controls.Add($shortcut)
    $launch=New-Object Windows.Forms.CheckBox
    $launch.Text='Kurulumdan sonra aç';$launch.Checked=$true
    $launch.SetBounds(26,394,550,27);$form.Controls.Add($launch)
    $cancel=New-Object Windows.Forms.Button
    $cancel.Text='Vazgeç';$cancel.SetBounds(366,452,112,38)
    $cancel.FlatStyle='Flat';$cancel.FlatAppearance.BorderColor=[Drawing.Color]::FromArgb(184,197,216)
    $cancel.DialogResult=[Windows.Forms.DialogResult]::Cancel
    $form.Controls.Add($cancel);$form.CancelButton=$cancel
    Round-Control $cancel 10
    $install=New-Object Windows.Forms.Button
    $install.Text='Kur';$install.SetBounds(490,452,126,38)
    $install.BackColor=[Drawing.Color]::FromArgb(43,95,225)
    $install.ForeColor=[Drawing.Color]::White;$install.FlatStyle='Flat'
    $install.FlatAppearance.BorderSize=0
    $install.DialogResult=[Windows.Forms.DialogResult]::OK
    $form.Controls.Add($install);$form.AcceptButton=$install
    Round-Control $install 10
    if($form.ShowDialog() -ne 'OK'){exit 0}
    if([string]::IsNullOrWhiteSpace($folder.Text)){throw 'Kurulum klasÃ¶rÃ¼ boÅŸ olamaz.'}
    $dir=[IO.Path]::GetFullPath($folder.Text)
    $exe=Join-Path $dir 'rustfiles.exe'
    $files=@('rustfiles.exe','RustFiles-source.zip','LICENSE','NOTICE','THIRD_PARTY_LICENSES.md','THIRD_PARTY_NOTICES.md')
    if((Test-Path -LiteralPath $exe) -and -not (Test-Path -LiteralPath (Join-Path $dir 'RustFiles-source.zip'))){
        throw 'Bu klasÃ¶rde baÅŸka bir rustfiles.exe var. FarklÄ± klasÃ¶r seÃ§in.'
    }
    $running=Get-Process rustfiles -ErrorAction SilentlyContinue | Where-Object {try {$_.Path -eq $exe} catch {$false}}
    if($running){throw 'GÃ¼ncellemeden Ã¶nce RustFiles uygulamasÄ±nÄ± kapatÄ±n.'}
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
