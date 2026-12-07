{
  age,
  gitMinimal,
  mkShellNoCC,
  sops,
  treefmt-wrapped,
}:
mkShellNoCC {
  name = "nixos";

  packages = [
    age
    gitMinimal
    sops
    treefmt-wrapped
  ]
  ++ treefmt-wrapped.runtimeInputs;
}
