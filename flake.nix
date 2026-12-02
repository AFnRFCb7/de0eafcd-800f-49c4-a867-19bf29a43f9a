{
    inputs = { } ;
    outputs =
        { self } :
            { input ? x : x , output ? x : x } :
                let
                    implementation =
                        { ... } @module :
                            let
                                identified = input module ;
                                in
                                    with identified ;
                                        {
                                            options.studio =
                                                {
                                                    directory = lib.mkOption { type = lib.types.str ; } ;
                                                    repository =
                                                        lib.mkOption
                                                            {
                                                                default = { } ;
                                                                type =
                                                                    let
                                                                        leaf =
                                                                            lib.types.submodule
                                                                                {
                                                                                    options =
                                                                                        {
                                                                                            configs = lib.mkOption { default = { } ; type = lib.types.attrsOf lib.types.str ; } ;
                                                                                            hooks = lib.mkOption { default = { } ; type = lib.types.attrsOf lib.types.path ; } ;
                                                                                            remotes = lib.mkOption { default = { } ; type= lib.types.attrsOf lib.types.str ; } ;
                                                                                            # submodules = lib.mkOption { default = { } ; type = lib.types.attrsOf leaf ; } ;
                                                                                            # init = lib.mkOption { default = null ; type = lib.types.nullOr lib.types.path ; } ;
                                                                                        } ;
                                                                                } ;
                                                                        node = lib.types.attrsOf node ;
                                                                        in node ;
                                                            } ;
                                                    utilities =
                                                        {
                                                            idea =
                                                                lib.mkOption
                                                                    {
                                                                        default =
                                                                            pkgs.writeShellApplication
                                                                                {
                                                                                    name = "studio" ;
                                                                                    runtimeInputs = [ pkgs.coreutils pkgs.git pkgs.jetbrains.idea-community ] ;
                                                                                    text =
                                                                                        let
                                                                                            mapper =
                                                                                                name : value :
                                                                                                    ''
                                                                                                        mkdir --parents "${ config.studio.directory }/${ name }"
                                                                                                        cd "${ config.studio.directory }/${ name }"
                                                                                                        git init
                                                                                                        ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value ''git config "${ name }" "${ if builtins.typeOf value == "path" then ''!${ builtins.toString value }'' else builtins.toString value } }"'' ) value.configs ) ) }
                                                                                                        ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value ''ln --symbolic --force "${ value }" ".git/hooks/${ name }"'' ) value.hooks ) ) }
                                                                                                        ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs ( name : value ''if git remote get-url "${ name } ; then git remote set-url "${ name }" "${ value }" ; else git remote add "${ name }" "${ value }" ; fi'' ) value.remotes ) ) }
                                                                                                    '' ;
                                                                                            in
                                                                                                ''
                                                                                                    mkdir --parents "${ config.studio.directory }"
                                                                                                    ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs mapper config.studio.repository ) ) }
                                                                                                    idea-community "${ config.studio.directory }"
                                                                                                '' ;

                                                                                } ;
                                                                        type = lib.types.package ;
                                                                    } ;
                                                        } ;
                                                } ;
                                        } ;
                    in
                        {
                            check = check ;
                            checks = checks ;
                            implementation = implementation ;
                        } ;
}