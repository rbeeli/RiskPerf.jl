using Pkg

cd(@__DIR__)
# docs/Project.toml takes RiskPerf from the repository itself (`[sources]`), so the build never
# edits the environment's tracked files.
Pkg.activate(".")
Pkg.instantiate()

using Documenter: Documenter
using DocumenterVitepress
using RiskPerf

const DOCS_REPO = "github.com/rbeeli/RiskPerf.jl"
const DEPLOY_REPO = "github.com/rbeeli/RiskPerf.jl.git"

pages = [
    "Home" => "index.md",
    "Getting Started" => "getting_started.md",
    "Conventions" => "conventions.md",
    "API Reference" => [
        "Overview" => "api.md",
        "Returns And Drawdowns" => "reference/returns.md",
        "Risk-Adjusted Performance" => "reference/performance.md",
        "Tail Risk And Moments" => "reference/tail_risk.md",
        "Portfolio Risk" => "reference/portfolio.md",
        "Sample Comparison" => "reference/comparison.md",
    ],
]

function deploy_decision()
    decision = Documenter.deploy_folder(
        Documenter.auto_detect_deploy_system();
        repo=DOCS_REPO,
        devbranch="main",
        devurl="dev",
        push_preview=true,
    )

    if decision.all_ok && !decision.is_preview && decision.subfolder == "dev"
        return Documenter.DeployDecision(;
            all_ok=decision.all_ok,
            branch=decision.branch,
            is_preview=decision.is_preview,
            repo=decision.repo,
            subfolder="",
        )
    end

    return decision
end

deployment = deploy_decision()

Documenter.makedocs(
    sitename="RiskPerf.jl",
    repo=Documenter.Remotes.GitHub("rbeeli", "RiskPerf.jl"),
    modules=[RiskPerf],
    # The manual documents the public API; internal helpers keep their docstrings for developers.
    checkdocs=:exports,
    format=DocumenterVitepress.MarkdownVitepress(;
        repo=DOCS_REPO,
        devurl="dev",
        devbranch="main",
        description="Quantitative risk and performance analysis for financial time series in Julia.",
        deploy_decision=deployment,
    ),
    pages=pages,
    warnonly=get(ENV, "CI", "false") != "true",
    pagesonly=true,
)

Documenter.deploydocs(
    repo=DEPLOY_REPO,
    target=joinpath("build", "1"),
    versions=nothing,
    push_preview=true,
    devbranch="main",
)
