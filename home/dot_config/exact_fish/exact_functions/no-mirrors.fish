function no-mirrors --wraps="env" --description="Run a command bypassing configured package/tool mirrors"
    # Bypass mirrors configured in environment.d, bunfig.toml, go/env, mise/config.toml, pip.conf, uv.toml, and npmrc.
    # - Rustup: https://rust-lang.github.io/rustup/environment-variables.html (set via environment.d/environment.conf)
    # - Bun: https://bun.com/docs/runtime/bunfig
    # - Go: https://go.dev/ref/mod#environment-variables
    # - mise: https://mise.jdx.dev/configuration/settings.html#node-mirror_url
    # - mise: https://mise.jdx.dev/configuration/settings.html#pypi-registry_url
    # - npm: https://docs.npmjs.com/cli/v11/using-npm/config
    # - pip: https://pip.pypa.io/en/stable/topics/configuration/#environment-variables
    # - uv: https://docs.astral.sh/uv/reference/environment/#uv_default_index
    # - uv: https://docs.astral.sh/uv/reference/environment/#uv_python_install_mirror
    command env \
        --unset=RUSTUP_DIST_SERVER \
        --unset=RUSTUP_UPDATE_ROOT \
        BUN_CONFIG_REGISTRY='https://registry.npmjs.org/' \
        GOPROXY='https://proxy.golang.org,direct' \
        MISE_NODE_MIRROR_URL='https://nodejs.org/dist/' \
        MISE_PYPI_REGISTRY_URL='https://pypi.org/simple/{}' \
        PIP_INDEX_URL='https://pypi.org/simple' \
        UV_DEFAULT_INDEX='https://pypi.org/simple' \
        UV_PYTHON_INSTALL_MIRROR='https://github.com/astral-sh/python-build-standalone/releases/download' \
        npm_config_registry='https://registry.npmjs.org' \
        $argv
end
