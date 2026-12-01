# uv
export PATH="/home/goku/.local/bin:$PATH"

# go (XDG)
export GOPATH="${XDG_DATA_HOME:-$HOME/.local/share}/go"
export GOMODCACHE="${XDG_CACHE_HOME:-$HOME/.cache}/go/mod"
export GOCACHE="${XDG_CACHE_HOME:-$HOME/.cache}/go/build"
export PATH="$GOPATH/bin:$PATH"

# gcloud (XDG)
export CLOUDSDK_CONFIG="${XDG_CONFIG_HOME}/gcloud"

if [ -d "${XDG_DATA_HOME}/google-cloud-sdk/bin" ]; then
    export PATH="$PATH:${XDG_DATA_HOME}/google-cloud-sdk/bin"
fi

# aliases

alias qwen="llama cli -hf unsloth/Qwen3.6-35B-A3B-GGUF:UD-IQ1_M -ngl 99 --cpu-moe -fa on" 

# cargo

export PATH="$HOME/.cargo/bin:$PATH"
