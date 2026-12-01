{
  description = "Ausredekönig 2026 — statischer Jahresbericht";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" "x86_64-darwin" ];
      forAll = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});
    in {
      devShells = forAll (pkgs: {
        default = pkgs.mkShell {
          packages = [ pkgs.nodejs_22 ];
          shellHook = ''
            echo "Vorschau:  nix run .   →  http://localhost:8099"
          '';
        };
      });

      # Lokale Vorschau: nix run
      apps = forAll (pkgs: {
        default = {
          type = "app";
          program = toString (pkgs.writeShellScript "vorschau" ''
            cd "''${1:-.}"
            exec ${pkgs.nodejs_22}/bin/node -e '
              const http=require("http"),fs=require("fs"),p=require("path");
              const T={".html":"text/html; charset=utf-8",".css":"text/css; charset=utf-8"};
              http.createServer((q,s)=>{
                const f=q.url==="/"?"/index.html":decodeURIComponent(q.url.split("?")[0]);
                try{const b=fs.readFileSync("."+f);
                  s.writeHead(200,{"Content-Type":T[p.extname(f)]||"application/octet-stream"});s.end(b);}
                catch(e){s.writeHead(404);s.end("nicht gefunden");}
              }).listen(8099,()=>console.log("http://localhost:8099"));
            '
          '');
        };
      });
    };
}
