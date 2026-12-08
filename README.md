# nix

this is my personal nix config, i use it on a few systems, it is currently using nix 26.11 with lix and sops-nix for secrets

as of rn i have three hosts:
- gcp: small cloud vm running wireguard and proxying my home services
- thistle: lenovo ideapad flex 5 (ryzen 5 5500u) home server
- nettle: lenovo v15 g4 (i5-13420h) home server

the two laptops sit at home on wifi and tunnel back to gcp over wireguard so i can reach them from home directly or expose things through gcp

thank you to [isabelroses](https://github.com/isabelroses/dotfiles) for inspiration with the layout from her dotfiles, and for just being a good friend
