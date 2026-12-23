$ErrorActionPreference = "Stop"
$root = "C:\Users\zzf29\Desktop\期末大作业"
$src  = Join-Path $root "prototype\wander.html"
$lib  = Join-Path $root "wander\lib"
$t    = Get-Content -LiteralPath $src -Raw

$ds = $t.IndexOf('const DICT')
$zhS = $t.IndexOf('zh:{', $ds)
$enS = $t.IndexOf('en:{', $zhS + 1)
$koS = $t.IndexOf('ko:{', $enS + 1)
$de  = $t.IndexOf('};', $koS)
$blocks = @{
  zh = $t.Substring($zhS, $enS - $zhS)
  en = $t.Substring($enS, $koS - $enS)
  ko = $t.Substring($koS, $de - $koS)
}

$re = [regex]'([A-Za-z0-9_]+)\s*:\s*"((?:[^"\\]|\\.)*)"'
function Esc([string]$s) { $s.Replace('\','\\').Replace('"','\"') }

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine('// 自动生成自 prototype/wander.html 的 DICT，请勿手改。')
[void]$sb.AppendLine('// 三语：zh / en / ko，键名与原型完全一致。')
[void]$sb.AppendLine('')
[void]$sb.AppendLine('class AppStrings {')
[void]$sb.AppendLine('  AppStrings._();')
[void]$sb.AppendLine('')
$supportedLanguages = @('zh', 'en', 'ko') | ForEach-Object { '"' + $_ + '"' }
$supportedText = $supportedLanguages -join ', '
[void]$sb.AppendLine("  static const List<String> supported = [$supportedText];")
[void]$sb.AppendLine('')
[void]$sb.AppendLine('  static const Map<String, Map<String, String>> _data = {')
foreach ($k in @('zh','en','ko')) {
  [void]$sb.AppendLine('    "' + $k + '": {')
  $m = $re.Matches($blocks[$k])
  foreach ($x in $m) {
    $key = $x.Groups[1].Value
    $val = Esc $x.Groups[2].Value
    [void]$sb.AppendLine('      "' + $key + '": "' + $val + '",')
  }
  [void]$sb.AppendLine('    },')
}
[void]$sb.AppendLine('  };')
[void]$sb.AppendLine('')
[void]$sb.AppendLine('  static String of(String lang, String key) {')
[void]$sb.AppendLine('    final m = _data[lang] ?? _data["zh"]!;')
[void]$sb.AppendLine('    return m[key] ?? _data["zh"]![key] ?? key;')
[void]$sb.AppendLine('  }')
[void]$sb.AppendLine('')
[void]$sb.AppendLine('  static Map<String, String> all(String lang) => _data[lang] ?? _data["zh"]!;')
[void]$sb.AppendLine('')
[void]$sb.AppendLine('  static const Map<String, String> labels = {')
[void]$sb.AppendLine('    "zh": "中文",')
[void]$sb.AppendLine('    "en": "English",')
[void]$sb.AppendLine('    "ko": "한국어",')
[void]$sb.AppendLine('  };')
[void]$sb.AppendLine('}')

New-Item -ItemType Directory -Force -Path (Join-Path $lib "core") | Out-Null
$out = Join-Path $lib "core\i18n.dart"
[System.IO.File]::WriteAllText($out, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))

foreach ($k in @('zh','en','ko')) {
  "$k keys: " + (($re.Matches($blocks[$k])).Count)
}
"written: $out  (" + (Get-Item -LiteralPath $out).Length + " bytes)"
