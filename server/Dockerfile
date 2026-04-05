FROM debian:testing-slim 

ENV STACK_VER=3.9.3

WORKDIR /opt/build

RUN apt-get update
RUN apt-get install -y --no-install-recommends xz-utils make upx libgmp-dev file \
            zlib1g-dev libtinfo-dev libsqlite3-0 libsqlite3-dev ca-certificates g++ git curl

RUN curl -fSL https://github.com/commercialhaskell/stack/releases/download/v${STACK_VER}/stack-${STACK_VER}-linux-x86_64.tar.gz -o stack.tar.gz
RUN tar -xf stack.tar.gz -C /usr/local/bin --strip-components=1
            
RUN apt-get install -y libocct-data-exchange-7.9 libocct-data-exchange-dev \
    libocct-draw-7.9 libocct-draw-dev \
    libocct-foundation-7.9 libocct-foundation-dev \
    libocct-modeling-algorithms-7.9 libocct-modeling-algorithms-dev \
    libocct-modeling-data-7.9 libocct-modeling-data-dev \
    libocct-ocaf-7.9 libocct-ocaf-dev \
    libocct-visualization-7.9 libocct-visualization-dev \
    occt-misc 

COPY package.yaml stack.yaml stack.yaml.lock /opt/build/

RUN stack build --only-dependencies

COPY . /opt/build/

RUN ls /opt/./build/

RUN stack build # --copy-bins

ENTRYPOINT ["stack", "run", "server-exe"]