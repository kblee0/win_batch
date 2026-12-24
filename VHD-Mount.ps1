<#
.SYNOPSIS
    VHD/VHDX 가상 디스크 마운트/언마운트 스크립트

.DESCRIPTION
    VHD/VHDX 이미지를 드라이브 문자 또는 NTFS 디렉터리에 마운트하거나 언마운트합니다.

.EXAMPLE
    .\VHD-Mount.ps1 D:\img\data.vhdx D:
.EXAMPLE
    .\VHD-Mount.ps1 D:\img\data.vhdx C:\Mount\Data
.EXAMPLE
    .\VHD-Mount.ps1 -r D:\img\data.vhdx M:
.EXAMPLE
    .\VHD-Mount.ps1 -u D:\img\data.vhdx
#>

[CmdletBinding(DefaultParameterSetName = 'Mount')]
param(
    [Parameter(Position = 0)]
    [string]$ImagePath,

    [Parameter(ParameterSetName = 'Mount', Position = 1)]
    [string]$TargetPath,

    [Parameter(ParameterSetName = 'Unmount')]
    [Alias('u')]
    [switch]$Unmount,

    [Parameter(ParameterSetName = 'Mount')]
    [Alias('r')]
    [switch]$ReadOnly
)

# ---------------------------------------------------------
# 관리자 권한 확인
# ---------------------------------------------------------
if (-not (
    New-Object Security.Principal.WindowsPrincipal(
        [Security.Principal.WindowsIdentity]::GetCurrent()
    )
).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {

    Write-Output "[오류] 관리자 권한이 필요합니다."
    exit 1
}

# ---------------------------------------------------------
# 사용법 출력
# ---------------------------------------------------------
function Show-Usage {
    Write-Output @"

Usage:
  VHD-Mount.ps1 [-r] <Image Path> <Drive Letter | Mount Path>
  VHD-Mount.ps1 -u <Image Path>

Options:
  -r, -ReadOnly    ReadOnly 모드
  -u, -Unmount     언마운트

Examples:
  .\VHD-Mount.ps1 D:\img\data.vhdx D:
  .\VHD-Mount.ps1 D:\img\data.vhdx C:\Mount\Data
  .\VHD-Mount.ps1 -r D:\img\data.vhdx M:
  .\VHD-Mount.ps1 -u D:\img\data.vhdx

"@
    exit 1
}

# ---------------------------------------------------------
# AccessPath 제거
# ---------------------------------------------------------
function Remove-AllPartitionAccessPaths {
    param(
        [Parameter(Mandatory)]
        $Partition
    )

    foreach ($path in $Partition.AccessPaths) {
        # GUID Volume 경로 제외
        if ($path -match '^\\\\\?\\Volume\{') {
            continue
        }
        try {
            Remove-PartitionAccessPath `
                -DiskNumber $Partition.DiskNumber `
                -PartitionNumber $Partition.PartitionNumber `
                -AccessPath $path `
                -Confirm:$false `
                -ErrorAction Stop
        }
        catch {
            Write-Output "[경고] 기존 액세스 경로 제거 실패 ($path): $_"
        }
    }
}

# ---------------------------------------------------------
# 마운트 대상 경로 검증 및 정규화
# ---------------------------------------------------------
function Resolve-MountTarget {
    param(
        [Parameter(Mandatory)]
        [string]$Path
    )

    $trimmed = $Path.TrimEnd('\')

    if ($trimmed -match '^[A-Za-z]:$') {
        $driveRoot = "$($trimmed.ToUpper())\"
        if (Test-Path -LiteralPath $driveRoot) {
            throw "드라이브 문자 '$($trimmed.ToUpper())'는 이미 사용 중입니다."
        }
        return $driveRoot
    }

    if (-not (Test-Path -LiteralPath $trimmed -PathType Container)) {
        throw "마운트 포인트 디렉터리를 찾을 수 없습니다: $Path"
    }

    $resolved = (Resolve-Path -LiteralPath $trimmed -ErrorAction Stop).Path
    return "$($resolved.TrimEnd('\'))\"
}

# ---------------------------------------------------------
# 파라미터 검증
# ---------------------------------------------------------
if ([string]::IsNullOrWhiteSpace($ImagePath)) {
    Show-Usage
}

if (-not $Unmount -and [string]::IsNullOrWhiteSpace($TargetPath)) {
    Show-Usage
}

# ---------------------------------------------------------
# VHD 경로 확인
# ---------------------------------------------------------
if (-not (Test-Path -LiteralPath $ImagePath -PathType Leaf)) {
    Write-Output "[오류] VHD 파일을 찾을 수 없습니다: $ImagePath"
    exit 1
}

try {
    $ImagePath = (Resolve-Path -LiteralPath $ImagePath -ErrorAction Stop).Path
}
catch {
    Write-Output "[오류] VHD 경로 확인 실패: $_"
    exit 1
}

# ---------------------------------------------------------
# 언마운트
# ---------------------------------------------------------
if ($Unmount) {
    try {
        Write-Output "$ImagePath 언마운트 중..."

        $img = Get-DiskImage -ImagePath $ImagePath -ErrorAction Stop

        if (-not $img.Attached) {
            Write-Output "이미 언마운트된 상태입니다."
            exit 0
        }

        Dismount-DiskImage `
            -ImagePath $ImagePath `
            -ErrorAction Stop | Out-Null

        Write-Output "언마운트 완료."
        exit 0
    }
    catch {
        Write-Output "[오류] $_"
        exit 1
    }
}

# ---------------------------------------------------------
# 마운트
# ---------------------------------------------------------
$didMount = $false

try {
    $target = Resolve-MountTarget -Path $TargetPath
    $accessMode = if ($ReadOnly) { "ReadOnly" } else { "ReadWrite" }

    $existing = Get-DiskImage -ImagePath $ImagePath -ErrorAction Stop
    if ($existing.Attached) {
        throw "이미 마운트된 이미지입니다. 먼저 언마운트(-u)하세요."
    }

    Write-Output "'$ImagePath' -> '$target' 마운트 중 ($accessMode)..."

    $diskImage = Mount-DiskImage `
        -ImagePath $ImagePath `
        -Access $accessMode `
        -NoDriveLetter `
        -PassThru `
        -ErrorAction Stop
    $didMount = $true

    $excludedTypes = @(
        'Reserved', 'System', 'Recovery', 'Unknown',
        'Extended', 'XINT13 Extended', 'LDM Metadata'
    )

    # 부팅 직후 PnP/Storage 초기화 지연에 대비해 디스크·파티션·볼륨 준비까지 폴링
    $deadline = (Get-Date).AddSeconds(5)
    $disk = $null
    $partition = $null
    $retryCount = 0

    while ($true) {
        $refreshed = Get-DiskImage -ImagePath $ImagePath -ErrorAction SilentlyContinue
        if ($refreshed -and $refreshed.Attached -and ($null -ne $refreshed.Number)) {
            $disk = Get-Disk -Number $refreshed.Number -ErrorAction SilentlyContinue
        }
        elseif ($diskImage) {
            $disk = $diskImage | Get-Disk -ErrorAction SilentlyContinue
        }

        if ($disk) {
            $partition = Get-Partition -DiskNumber $disk.Number -ErrorAction SilentlyContinue |
                Where-Object {
                    ($_.Type -notin $excludedTypes) -and
                    ($_ | Get-Volume -ErrorAction SilentlyContinue)
                } |
                Select-Object -First 1

            if ($partition) {
                break
            }
        }

        if ((Get-Date) -ge $deadline) {
            break
        }
        $retryCount++
        Write-Output "[재시도 #$retryCount] 디스크/파티션/볼륨 준비 대기 중... ($ImagePath)"
        Start-Sleep -Milliseconds 300
    }

    if (-not $disk) {
        throw "마운트된 가상 디스크($ImagePath)의 디스크 정보를 가져올 수 없습니다."
    }

    if (-not $partition) {
        throw "마운트할 수 있는 데이터 파티션을 찾을 수 없습니다."
    }

    # 기존 마운트 제거
    Remove-AllPartitionAccessPaths $partition

    # 대상 디렉터리에 이전 마운트 포인트(재파스 포인트)가 남아 있으면 해제
    if ($target -notmatch '^[A-Za-z]:\\$') {
        $targetItem = Get-Item -LiteralPath $target.TrimEnd('\') -Force -ErrorAction SilentlyContinue
        if ($targetItem -and ($targetItem.Attributes -band [System.IO.FileAttributes]::ReparsePoint)) {
            Write-Output "기존 마운트 포인트 해제 중: $target"
            & mountvol.exe $target /D 2>&1 | Out-Null
        }
    }

    for ($attempt = 1; $attempt -le 5; $attempt++) {
        try {
            Add-PartitionAccessPath `
                -DiskNumber $partition.DiskNumber `
                -PartitionNumber $partition.PartitionNumber `
                -AccessPath $target `
                -ErrorAction Stop
            break
        }
        catch {
            if ($attempt -eq 5) {
                throw
            }
            Write-Output "[재시도 #$attempt] 마운트 경로 연결 재시도 중 ($target): $_"
            Start-Sleep -Milliseconds 300
        }
    }

    Write-Output "마운트 완료."
    exit 0
}
catch {
    Write-Output "[오류] $_"
    if ($didMount) {
        Dismount-DiskImage `
            -ImagePath $ImagePath `
            -ErrorAction SilentlyContinue | Out-Null
    }
    exit 1
}
