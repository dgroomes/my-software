const DIR = path self | path dirname

export def build [] {
    cd $DIR
    docker build --tag claude-code .
}

export def build-2 [] {
    cd $DIR
    docker compose
    docker build --tag claude-code .
}

export def run [] {
    cd $DIR
    docker run --rm -it claude-code /bin/bash
}
