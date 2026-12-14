{
  gcp = {
    arch = "x86_64";
    modules = [ ./gcp ];
  };

  moss = {
    arch = "aarch64";
    class = "darwin";
    modules = [ ./moss ];
  };

  nettle = {
    arch = "x86_64";
    modules = [ ./nettle ];
  };

  thistle = {
    arch = "x86_64";
    modules = [ ./thistle ];
  };
}
