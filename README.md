# nix

this is my personal nix config, i use it on a few systems, it is currently using nix 26.11 with lix, sops-nix for secrets, and nix-darwin + home-manager for macos

as of rn i have four hosts:
- gcp: small cloud vm running wireguard and proxying my home services
- thistle: lenovo ideapad flex 5 (ryzen 5 5500u) home server
- nettle: lenovo v15 g4 (i5-13420h) home server
- moss: macbook pro (m4 pro) daily driver i personally use, mainly for programming and browsing web

the two home server laptops sit at home on wifi and tunnel back to gcp over wireguard so i can reach them from home directly or expose things through gcp, and moss connects over wireguard too

thank you to [isabelroses](https://github.com/isabelroses/dotfiles) for inspiration with the layout from her dotfiles, and for just being a good friend
