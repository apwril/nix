{
  runCommandLocal,
  self,
  stdenvNoCC,
}:
let
  fmt = self.formatter.${stdenvNoCC.hostPlatform.system};
in
runCommandLocal "formatting-checks"
  {
    nativeBuildInputs = [ fmt ];
    __structuredAttrs = true;
    strictDeps = true;
  }
  ''
    cp -r --no-preserve=mode ${self} src
    cd src
    treefmt --ci
    touch $out
  ''
