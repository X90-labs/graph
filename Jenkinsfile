// Declarative pipeline for Graph. It mirrors .github/workflows/verify.yaml: pick one
// component and only its stage runs, on the agent its toolchain needs. Optional
// stages build and push the images and deploy them to Kubernetes after approval.
//
// Agent labels, credentials, and plugins are documented in infra/jenkins/README.md.
// This file has not been run on a Jenkins server yet.

pipeline {
    agent none

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '20'))
        timeout(time: 90, unit: 'MINUTES')
    }

    parameters {
        choice(
            name: 'COMPONENT',
            choices: ['web', 'api', 'engine', 'ai', 'contracts', 'infra', 'kubernetes',
                      'desktop-linux', 'desktop-windows', 'desktop-macos', 'android', 'ios'],
            description: 'Component to verify'
        )
        booleanParam(
            name: 'BUILD_IMAGES',
            defaultValue: false,
            description: 'Build the web, api, engine, and ai production images.'
        )
        string(
            name: 'IMAGE_REGISTRY',
            defaultValue: '',
            description: 'Registry prefix such as registry.example.com/graph. Empty keeps the images local and skips the push.'
        )
        booleanParam(
            name: 'DEPLOY',
            defaultValue: false,
            description: 'Deploy to Kubernetes after a manual approval. Needs BUILD_IMAGES and IMAGE_REGISTRY.'
        )
        string(
            name: 'K8S_OVERLAY',
            defaultValue: 'dev',
            description: 'Overlay under infra/kubernetes/overlays to deploy.'
        )
    }

    stages {
        stage('Web') {
            when { beforeAgent true; expression { params.COMPONENT == 'web' } }
            agent { docker { image 'oven/bun:1.4.0'; args '-e HOME=/tmp' } }
            steps {
                sh 'bun install --frozen-lockfile'
                dir('apps/web') {
                    sh '''
                        bun run --bun check
                        bun run --bun lint
                        bun run --bun build
                        bun run --bun test:unit --run --project server
                    '''
                }
            }
        }

        stage('API') {
            when { beforeAgent true; expression { params.COMPONENT == 'api' } }
            agent { docker { image 'oven/bun:1.4.0'; args '-e HOME=/tmp' } }
            steps {
                sh 'bun install --frozen-lockfile'
                dir('services/api') {
                    sh '''
                        bun run typecheck
                        bun run lint
                        bun run test
                        bun run build
                    '''
                }
            }
        }

        stage('Contracts') {
            when { beforeAgent true; expression { params.COMPONENT == 'contracts' } }
            agent { docker { image 'oven/bun:1.4.0'; args '-e HOME=/tmp' } }
            steps {
                sh 'bun install --frozen-lockfile'
                sh 'bun run check:contracts'
            }
        }

        stage('Engine') {
            when { beforeAgent true; expression { params.COMPONENT == 'engine' } }
            agent { docker { image 'golang:1.25'; args '-e HOME=/tmp' } }
            steps {
                dir('services/engine') {
                    sh '''
                        test -z "$(gofmt -l .)"
                        go vet ./...
                        go test ./...
                        go build ./cmd/engine
                    '''
                }
            }
        }

        stage('AI') {
            when { beforeAgent true; expression { params.COMPONENT == 'ai' } }
            agent { docker { image 'python:3.12-slim-bookworm'; args '-e HOME=/tmp' } }
            steps {
                dir('services/ai') {
                    sh '''
                        pip install --user uv==0.11.16
                        export PATH="$HOME/.local/bin:$PATH"
                        uv sync --locked
                        uv run --locked ruff check .
                        uv run --locked ruff format --check .
                        uv run --locked pytest
                    '''
                }
            }
        }

        stage('Infrastructure') {
            when { beforeAgent true; expression { params.COMPONENT == 'infra' } }
            agent { label 'linux && docker' }
            steps {
                sh "docker compose --profile '*' config --quiet"
            }
        }

        stage('Kubernetes manifests') {
            when { beforeAgent true; expression { params.COMPONENT == 'kubernetes' } }
            agent { label 'linux && kubectl' }
            steps {
                // Render with the same flag the deploy uses, then cross-check the result.
                sh 'kubectl kustomize infra/kubernetes/overlays/dev --load-restrictor=LoadRestrictionsNone > rendered.yaml'
                sh 'kubectl kustomize infra/kubernetes/base > /dev/null'
                script {
                    docker.image('oven/bun:1.4.0').inside('-e HOME=/tmp') {
                        sh 'bun scripts/verification/check-kubernetes.ts rendered.yaml'
                    }
                }
            }
        }

        stage('Desktop Linux') {
            when { beforeAgent true; expression { params.COMPONENT == 'desktop-linux' } }
            agent { label 'linux && gtk4' }
            steps {
                // Compiles only. Opening the window needs a graphical session.
                sh 'dotnet build apps/desktop-linux/GraphDesktop.csproj'
            }
        }

        stage('Android') {
            when { beforeAgent true; expression { params.COMPONENT == 'android' } }
            agent { label 'linux && android' }
            steps {
                dir('apps/mobile/android') {
                    sh './gradlew lintDebug testDebugUnitTest assembleDebug'
                }
            }
        }

        stage('Desktop Windows') {
            when { beforeAgent true; expression { params.COMPONENT == 'desktop-windows' } }
            agent { label 'windows' }
            steps {
                // rust-toolchain.toml is the single source of the Rust version.
                powershell '''
                    $ErrorActionPreference = 'Stop'
                    function Run { & $args[0] $args[1..($args.Length - 1)]; if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE } }
                    $channel = (Select-String -Path rust-toolchain.toml -Pattern 'channel\\s*=\\s*"([^"]+)"').Matches[0].Groups[1].Value
                    Run rustup toolchain install $channel --profile minimal --component rustfmt --component clippy
                    Run rustup target add x86_64-pc-windows-msvc --toolchain $channel
                    Run cmake --version
                    Run cargo fmt --all -- --check
                    Run cargo check --workspace --locked
                    Run cargo clippy --workspace --all-targets --locked -- -D warnings
                    Run cargo test --workspace --locked
                    Run cargo build --release -p graph-desktop-windows --target x86_64-pc-windows-msvc --locked
                '''
                archiveArtifacts artifacts: 'target/x86_64-pc-windows-msvc/release/graph-desktop-windows.exe',
                    fingerprint: true, onlyIfSuccessful: true
            }
        }

        stage('Desktop macOS') {
            when { beforeAgent true; expression { params.COMPONENT == 'desktop-macos' } }
            agent { label 'macos' }
            steps {
                dir('apps/desktop-macos') {
                    sh 'swift build'
                }
            }
        }

        stage('iOS') {
            when { beforeAgent true; expression { params.COMPONENT == 'ios' } }
            agent { label 'macos' }
            steps {
                dir('apps/mobile/ios') {
                    sh '''
                        xcodegen generate
                        xcodebuild -project GraphMobileIOS.xcodeproj -scheme GraphMobileIOS \
                            -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
                    '''
                }
            }
        }

        stage('Build images') {
            when { beforeAgent true; expression { params.BUILD_IMAGES } }
            agent { label 'linux && docker' }
            steps {
                script {
                    def tag = sh(returnStdout: true, script: 'git rev-parse --short=12 HEAD').trim()
                    def prefix = params.IMAGE_REGISTRY ? "${params.IMAGE_REGISTRY}/" : ''
                    env.IMAGE_TAG = tag

                    // The api and web builds use the repository root as their context.
                    sh "docker build -f services/api/Dockerfile --target runtime -t ${prefix}graph-api:${tag} ."
                    sh "docker build -f apps/web/Dockerfile --target runtime -t ${prefix}graph-web:${tag} ."
                    sh "docker build --target runtime -t ${prefix}graph-engine:${tag} services/engine"
                    sh "docker build -t ${prefix}graph-ai:${tag} services/ai"

                    if (params.IMAGE_REGISTRY) {
                        def registryHost = params.IMAGE_REGISTRY.tokenize('/')[0]
                        withCredentials([usernamePassword(credentialsId: 'graph-registry',
                                usernameVariable: 'REGISTRY_USER', passwordVariable: 'REGISTRY_PASSWORD')]) {
                            // Single quotes: the shell, not Groovy, expands the secrets.
                            sh 'echo "$REGISTRY_PASSWORD" | docker login "' + registryHost + '" -u "$REGISTRY_USER" --password-stdin'
                        }
                        for (name in ['api', 'web', 'engine', 'ai']) {
                            sh "docker push ${prefix}graph-${name}:${tag}"
                        }
                    }
                }
            }
        }

        stage('Approve deploy') {
            when {
                beforeAgent true
                allOf {
                    expression { params.DEPLOY }
                    expression { params.BUILD_IMAGES }
                    expression { params.IMAGE_REGISTRY }
                }
            }
            agent none
            steps {
                // Deploying changes a real cluster, so a person approves it first.
                input message: "Deploy ${params.K8S_OVERLAY} to Kubernetes?", ok: 'Deploy'
            }
        }

        stage('Deploy') {
            when {
                beforeAgent true
                allOf {
                    expression { params.DEPLOY }
                    expression { params.BUILD_IMAGES }
                    expression { params.IMAGE_REGISTRY }
                }
            }
            agent { label 'linux && kubectl && kustomize' }
            steps {
                withCredentials([file(credentialsId: 'graph-kubeconfig', variable: 'KUBECONFIG')]) {
                    sh '''
                        set -eu
                        cd "infra/kubernetes/overlays/$K8S_OVERLAY"
                        for name in api engine ai web; do
                            kustomize edit set image "graph-$name=$IMAGE_REGISTRY/graph-$name:$IMAGE_TAG"
                        done
                        kustomize build --load-restrictor LoadRestrictionsNone . | kubectl apply -f -
                        for name in api engine ai web; do
                            kubectl -n graph rollout status "deployment/$name" --timeout=180s
                        done
                    '''
                }
            }
        }
    }
}
