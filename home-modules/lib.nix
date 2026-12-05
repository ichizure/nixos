{ config, inputs, ... }:
{
  config.lib.dotfiles.mkSymlink =
    dir: config.lib.file.mkOutOfStoreSymlink "${inputs.settings.nixosPath}/dotfiles/${dir}";
}
