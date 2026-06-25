self: {
  imports = [
    ./amd.nix
  ];

  # Pass inputs to all modules via _module.args
  _module.args = {
    inputs = self.inputs;
  };
}
