{
    inputs = { } ;
    outputs =
        { self } :
            {
                lib =
                    { input ? x : x , output ? x : x } :
                        let
                            check =
                                system : runNixosTest : { pass } :
                                    runNixosTest
                                        {
                                            name = "personal-machine" ;
                                            nodes.client = { ... } : { } ;
                                            testScript =
                                                if pass then
                                                    ''
                                                        client.wait_for_unit("multi-user.target")
                                                    ''
                                                else
                                                    ''
                                                        assert False, "Intentional test failure"
                                                    '' ;
                                        } ;
                            implementation =
                                { pkgs , ... } @module :
                                    let
                                        identified = input module ;
                                        in
                                            with identified ;
                                                {
                                                    options.studio =
                                                        {
                                                            packages =
                                                                {
                                                                    idea =
                                                                        pkgs.writeShellApplication
                                                                            {
                                                                                name = "idea" ;
                                                                                 runtimeInputs = [ config.studio.packages.studio pkgs.jetbrains.idea-community ] ;
                                                                                text =
                                                                                    ''
                                                                                        STUDIO_DIRECTORY="$( studio )"
                                                                                        idea-community "$STUDIO_DIRECTORY"
                                                                                    '' ;
                                                                            } ;
                                                                    studio =
                                                                        pkgs.writeShellApplication
                                                                            {
                                                                                name = "studio" ;
                                                                                runtimeInputs = [ pkgs.coreutils pkgs.git ] ;
                                                                                text =
                                                                                    let
                                                                                        mapper =
                                                                                            name : value :
                                                                                                let
                                                                                                    mappers =
                                                                                                        {
                                                                                                            config =
                                                                                                                name : value :
                                                                                                                    ''
                                                                                                                        # shellcheck disable=SC2140
                                                                                                                        git config "${ name }" "${ builtins.toString value }"
                                                                                                                    '' ;
                                                                                                            hooks =
                                                                                                                name : value :
                                                                                                                    ''
                                                                                                                        # shellcheck disable=SC2140
                                                                                                                        ln --symbolic --force "${ value }" ".git/hooks/${ name }"
                                                                                                                    '' ;
                                                                                                            remotes =
                                                                                                                name : value :
                                                                                                                    ''
                                                                                                                        # shellcheck disable=SC2140
                                                                                                                        git remote add "${ name }" "${ value }"
                                                                                                                    '' ;
                                                                                                        } ;
                                                                                                    in
                                                                                                        ''
                                                                                                            mkdir --parents "$STUDIO_DIRECTORY/${ name }"
                                                                                                            cd "$STUDIO_DIRECTORY/${ name }"
                                                                                                            git init
                                                                                                            ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs mappers.config value.configs ) ) }
                                                                                                            ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs mappers.hooks value.hooks ) ) }
                                                                                                            ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs mappers.remotes value.remotes ) ) }
                                                                                                        '' ;
                                                                                        in
                                                                                            ''
                                                                                                STUDIO_DIRECTORY="$( mktemp --directory )"
                                                                                                export STUDIO_DIRECTORY
                                                                                                ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs mapper config.studio.repository ) ) }
                                                                                                echo "$STUDIO_DIRECTORY"
                                                                                            '' ;
                                                                            } ;
                                                                } ;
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
                                                                                                    configs = lib.mkOption { default = { } ; type = lib.types.attrsOf ( lib.types.oneOf [ lib.types.path lib.types.str ] ); } ;
                                                                                                    hooks = lib.mkOption { default = { } ; type = lib.types.attrsOf lib.types.path ; } ;
                                                                                                    init = lib.mkOption { default = null ; type = lib.types.nullOr lib.types.path ; } ;
                                                                                                    remotes = lib.mkOption { default = { } ; type= lib.types.attrsOf lib.types.str ; } ;
                                                                                                } ;
                                                                                        } ;
                                                                                node = lib.types.attrsOf leaf ;
                                                                                in node ;
                                                                    } ;
                                                        } ;
                                                } ;
                            in
                                {
                                    check = check ;
                                    checks = system : runNixosTest : { } ;
                                    implementation = implementation ;
                                } ;
            } ;
}