# nixpkgs-esp-dev reads tools.json from a fetchSubmodules derivation during
# evaluation. Supply the identical versioned manifest locally to avoid IFD.
# Remove when the upstream package accepts a manifest without building src.
final: prev: {
  esp-idf-full = prev.esp-idf-full.override {
    callPackage =
      path: args:
      final.callPackage path (
        args
        // final.lib.optionalAttrs (args ? toolSpecList) {
          toolSpecList = (builtins.fromJSON (builtins.readFile ../vendor/esp-idf/tools.json)).tools;
        }
      );
  };
}
