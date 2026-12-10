param(
  [string]$top = "uart_tb",
  [string[]]$files = @("rtl/uart.sv", "tb/uart_tb.sv")
)

# work.f: one path per line, relative to sim/ (where xvlog runs)
$lines = $files | ForEach-Object { "../$_" }
[System.IO.File]::WriteAllLines("$PWD\work.f", $lines)

cd sim
Remove-Item -Recurse -Force xsim.dir -ErrorAction SilentlyContinue

xvlog -sv -f ../work.f
if ($LASTEXITCODE -ne 0) { cd ..; exit 1 }   # stop if compile fails

xelab $top -debug typical -s sim_snap
if ($LASTEXITCODE -ne 0) { cd ..; exit 1 }

xsim sim_snap -gui
cd ..