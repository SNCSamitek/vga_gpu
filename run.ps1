param([Parameter(Mandatory)] $top)

$lines = @(
  Get-ChildItem rtl\*.sv | ForEach-Object { "../rtl/$($_.Name)" }
  Get-ChildItem tb\*.sv  | ForEach-Object { "../tb/$($_.Name)" }
)
[System.IO.File]::WriteAllLines("$PWD\work.f", $lines)

cd sim
Remove-Item -Recurse -Force xsim.dir -ErrorAction SilentlyContinue

xvlog -sv -f ../work.f
xelab $top -debug typical -s sim_snap
xsim sim_snap -gui
cd ..