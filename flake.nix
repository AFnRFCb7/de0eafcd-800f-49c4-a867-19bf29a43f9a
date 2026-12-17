{
    inputs = { write-lazy-shell-application.url = "github:AFnRFCb7/75785aa4-b09d-4224-92b3-f4ac9616efa2" ; } ;
    outputs =
        { self , write-lazy-shell-application } :
            {
                lib =
                    { input ? x : x , output ? x : x } :
                        let
                            check =
                                system : runNixosTest : { repository } :
                                    runNixosTest
                                        {
                                            name = "personal-machine" ;
                                            nodes.client =
                                                { config , pkgs , ... } :
                                                    {
                                                        config =
                                                            {
                                                                environment.systemPackages = [ config.studio.packages.check ] ;
                                                                studio.repository = repository ;
                                                                systemd.services.sequential-setup =
                                                                    {
                                                                        before = [ "multi-user.target" ] ;
                                                                        serviceConfig =
                                                                            {
                                                                                Type = "oneshot" ;
                                                                                ExecStart = "${ config.sequential.packages.setup }/bin/sequential" ;
                                                                                RemainAfterExit = true ;
                                                                            } ;
                                                                        wantedBy = [ "multi-user.target" ] ;
                                                                    } ;
                                                                users.users.user = { extraGroups = [ "sequential" ] ; isNormalUser = true ; } ;
                                                            } ;
                                                        imports =
                                                            [
                                                                implementation
                                                            ] ;
                                                    } ;
                                            testScript =
                                                ''
                                                    client.wait_for_unit("sequential-setup.service")
                                                    client.succeed("su - user -c 'check'")
                                                '' ;
                                        } ;
                            implementation =
                                { pkgs , ... } @module :
                                    let
                                        identified = input module ;
                                        in
                                            with identified ;
                                                {
                                                    key = "2685461387524151" ;
                                                    options.studio =
                                                        {
                                                            packages =
                                                                let
                                                                    studio =
                                                                        config.write-lazy-shell-application
                                                                            {
                                                                                channels = [ { name = "null" ; } ] ;
                                                                                exports = [ ] ;
                                                                                input = false ;
                                                                                meta = { ... } : { } ;
                                                                                mounts = { studio = { source = "/mounts/work/studio" ; type = "read-write-bind-file" ; } ; } ;
                                                                                name = "studio" ;
                                                                                output = false ;
                                                                                passthru = { ... } : { } ;
                                                                                posts = [ ] ;
                                                                                runtime-environment = { ... } : { } ;
                                                                                runtime-inputs = { pkgs , ... } : [ pkgs.coreutils pkgs.git ] ;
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
                                                                                                                        git config "${ name }" "${ builtins.toString value }" 2> /channels/null/standard-error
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
                                                                                                                        git remote add "${ name }" "${ value }" 2> /channels/null/standard-error
                                                                                                                    '' ;
                                                                                                        } ;
                                                                                                    in
                                                                                                        ''
                                                                                                            mkdir --parents "/mounts/studio/${ name }"
                                                                                                            cd /mounts/studio/${ name }
                                                                                                            git init 2> /channels/null/standard-error
                                                                                                            ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs mappers.config value.configs ) ) }
                                                                                                            ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs mappers.hooks value.hooks ) ) }
                                                                                                            ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs mappers.remotes value.remotes ) ) }
                                                                                                        '' ;
                                                                                        in
                                                                                            ''
                                                                                                cd /mounts/studio
                                                                                                ${ builtins.concatStringsSep "\n" ( builtins.attrValues ( builtins.mapAttrs mapper config.studio.repository ) ) }
                                                                                            '' ;
                                                                            } ;
                                                                    in
                                                                        {
                                                                            check =
                                                                                lib.mkOption
                                                                                    {
                                                                                        default =
                                                                                            config.write-lazy-shell-application
                                                                                                {
                                                                                                    channels = [ ] ;
                                                                                                    exports = [ ] ;
                                                                                                    input = false ;
                                                                                                    meta = { ... } : { } ;
                                                                                                    mounts =
                                                                                                        {
                                                                                                            "work/studio" = { source = null ; type = "temporary-directory" ; } ;
                                                                                                            "work/temporary" = { source = null ; type = "temporary-directory" ; } ;
                                                                                                        } ;
                                                                                                    name = "check" ;
                                                                                                    output = false ;
                                                                                                    passthru = { ... } : { } ;
                                                                                                    posts =
                                                                                                        [
                                                                                                            {
                                                                                                                runtime-inputs = { pkgs , ... } : [ pkgs.nix ] ;
                                                                                                                text =
                                                                                                                    ''
                                                                                                                        timeout ${ builtins.toString ( 24 * 60 * 60 ) }s nix-collect-garbage --max-jobs 1 --cores 1 --timeout ${ builtins.toString ( 60 * 60 ) }s
                                                                                                                    '' ;
                                                                                                            }
                                                                                                        ] ;
                                                                                                    runtime-environment = { ... } : { } ;
                                                                                                    runtime-inputs = { config , pkgs , ... } : [ studio ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            studio
                                                                                                            if [[ ! -d /mounts/work/studio ]]
                                                                                                            then
                                                                                                                echo no /mounts/work/studio
                                                                                                                exit 9
                                                                                                            fi
                                                                                                            if [[ ! -d /mounts/work/temporary ]]
                                                                                                            then
                                                                                                                echo no /mounts/work/temporary
                                                                                                                exit 9
                                                                                                            fi
                                                                                                        '' ;
                                                                                                } ;
                                                                                        type = lib.types.package ;
                                                                                    } ;
                                                                            emacs =
                                                                                lib.mkOption
                                                                                    {
                                                                                        default =
                                                                                            config.write-lazy-shell-application
                                                                                                {
                                                                                                    channels = [ ] ;
                                                                                                    exports = [ ] ;
                                                                                                    input = false ;
                                                                                                    meta = { ... } : { } ;
                                                                                                    mounts =
                                                                                                        {
                                                                                                            "work/studio" = { source = null ; type = "temporary-directory" ; } ;
                                                                                                            "work/temporary" = { source = null ; type = "temporary-directory" ; } ;
                                                                                                        } ;
                                                                                                    name = "emacs" ;
                                                                                                    output = false ;
                                                                                                    passthru = { ... } : { } ;
                                                                                                    posts =
                                                                                                        [
                                                                                                            {
                                                                                                                runtime-inputs = { pkgs , ... } : [ pkgs.nix ] ;
                                                                                                                text =
                                                                                                                    ''
                                                                                                                        timeout ${ builtins.toString ( 24 * 60 * 60 ) }s nix-collect-garbage --max-jobs 1 --cores 1 --timeout ${ builtins.toString ( 60 * 60 ) }s
                                                                                                                    '' ;
                                                                                                            }
                                                                                                        ] ;
                                                                                                    runtime-environment = { ... } : { } ;
                                                                                                    runtime-inputs =
                                                                                                        { config , pkgs , ... } :
                                                                                                            [
                                                                                                                pkgs.emacs
                                                                                                                studio
                                                                                                            ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            studio
                                                                                                            emacs /mounts/work
                                                                                                        '' ;
                                                                                                } ;
                                                                                        type = lib.types.package ;
                                                                                    } ;
                                                                            idea =
                                                                                lib.mkOption
                                                                                    {
                                                                                        default =
                                                                                            config.write-lazy-shell-application
                                                                                                {
                                                                                                    channels = [ ] ;
                                                                                                    exports = [ ] ;
                                                                                                    input = false ;
                                                                                                    meta = { ... } : { } ;
                                                                                                    mounts =
                                                                                                        {
                                                                                                            "work/studio" = { source = null ; type = "temporary-directory" ; } ;
                                                                                                            "work/temporary" = { source = null ; type = "temporary-directory" ; } ;
                                                                                                        } ;
                                                                                                    name = "idea" ;
                                                                                                    output = false ;
                                                                                                    passthru = { ... } : { } ;
                                                                                                    posts =
                                                                                                        [
                                                                                                            {
                                                                                                                runtime-inputs = { pkgs , ... } : [ pkgs.nix ] ;
                                                                                                                text =
                                                                                                                    ''
                                                                                                                        timeout ${ builtins.toString ( 24 * 60 * 60 ) }s nix-collect-garbage --max-jobs 1 --cores 1 --timeout ${ builtins.toString ( 60 * 60 ) }s
                                                                                                                    '' ;
                                                                                                            }
                                                                                                        ] ;
                                                                                                    runtime-environment = { ... } : { } ;
                                                                                                    runtime-inputs =
                                                                                                        { config , pkgs , ... } :
                                                                                                            [
                                                                                                                pkgs.jetbrains.idea-community
                                                                                                                studio
                                                                                                            ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            studio
                                                                                                            idea-community /mounts/work
                                                                                                        '' ;
                                                                                                } ;
                                                                                        type = lib.types.package ;
                                                                                    } ;
                                                                            shell =
                                                                                lib.mkOption
                                                                                    {
                                                                                        default =
                                                                                            config.write-lazy-shell-application
                                                                                                {
                                                                                                    channels = [ ] ;
                                                                                                    exports = [ ] ;
                                                                                                    input = false ;
                                                                                                    meta = { ... } : { } ;
                                                                                                    mounts =
                                                                                                        {
                                                                                                            "work/studio" = { source = null ; type = "temporary-directory" ; } ;
                                                                                                            "work/temporary" = { source = null ; type = "temporary-directory" ; } ;
                                                                                                        } ;
                                                                                                    name = "shell-7213432614227117" ;
                                                                                                    output = false ;
                                                                                                    passthru = { ... } : { } ;
                                                                                                    posts =
                                                                                                        [
#                                                                                                            {
#                                                                                                                runtime-inputs = { pkgs , ... } : [ pkgs.nix ] ;
#                                                                                                                text =
#                                                                                                                    ''
#                                                                                                                        timeout ${ builtins.toString ( 24 * 60 * 60 ) }s nix-collect-garbage --max-jobs 1 --cores 1 --timeout ${ builtins.toString ( 60 * 60 ) }s
#                                                                                                                    '' ;
#                                                                                                            }
                                                                                                        ] ;
                                                                                                    runtime-environment = { ... } : { } ;
                                                                                                    runtime-inputs =
                                                                                                        { config , pkgs , ... } :
                                                                                                            [
                                                                                                                (
                                                                                                                    pkgs.writeShellApplication
                                                                                                                        {
                                                                                                                            name = "shell" ;
                                                                                                                            runtimeInputs = [ ] ;
                                                                                                                            text =
                                                                                                                                ''
                                                                                                                                    cd "$1"
                                                                                                                                    if [[ -t 0 ]]; then
                                                                                                                                        echo "stdin is a terminal"
                                                                                                                                    else
                                                                                                                                        echo "stdin is NOT a terminal"
                                                                                                                                    fi

                                                                                                                                    if [[ -t 1 ]]; then
                                                                                                                                        echo "stdout is a terminal"
                                                                                                                                    else
                                                                                                                                        echo "stdout is NOT a terminal"
                                                                                                                                    fi

                                                                                                                                    if [[ -t 2 ]]; then
                                                                                                                                        echo "stderr is a terminal"
                                                                                                                                    else
                                                                                                                                        echo "stderr is NOT a terminal"
                                                                                                                                    fi
                                                                                                                                    exec ${ pkgs.bashInteractive }/bin/bash --noprofile --norc -i
                                                                                                                                '' ;
                                                                                                                        }
                                                                                                                )
                                                                                                                studio
                                                                                                            ] ;
                                                                                                    text =
                                                                                                        ''
                                                                                                            # studio
                                                                                                            shell /mounts/work
                                                                                                        '' ;
                                                                                                } ;
                                                                                        type = lib.types.package ;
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
                                    implementation = output implementation ;
                                } ;
            } ;
}