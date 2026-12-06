dir.create("inst", showWarnings=FALSE)
version.target <- file.path("inst", "IGRAPH_VERSION")
if (!file.exists(version.target)) {
    if (!file.copy(file.path("igraph", "IGRAPH_VERSION"), version.target)) {
        stop("failed to copy IGRAPH_VERSION")
    }
}

if (Sys.getenv("RIGRAPHLIB_USE_SYSTEM_LIBRARY", "0") == "1") {
    if (Sys.getenv("RIGRAPHLIB_FORCE_BUILD", "0") != "1") {
        quit('no', status=0)
    }
}

# Quitting if the output directory already exists.
# Only relevant to save time during development of this package.
install_path <- file.path(getwd(), "inst", "igraph")
if (file.exists(install_path)) {
    quit('no', status=0)
}

###################################
######### Configuration ###########
###################################

cmake <- biocmake::find()

options <- biocmake::formatArguments(biocmake::configure(fortran.compiler=FALSE))
options <- c(options, "-DIGRAPH_WARNINGS_AS_ERRORS=OFF")

# Turning off OpenMP as this doesn't play nice with forked processes, e.g., from MulticoreParam.
# It's also not supported consistently across platforms (e.g., Apple Clang doesn't have it),
# so turning it off should also reduce the potential for platform-specific bugs.
options <- c(options, "-DIGRAPH_OPENMP_SUPPORT=OFF")

# Setting up BLAS and LAPACK.
X <- sessionInfo()
blas_path <- X$BLAS
lapack_path <- X$LAPACK

if (file.exists(blas_path)) {
    options <- c(options,
        sprintf('-DBLAS_LIBRARIES="%s"', blas_path),
        "-DIGRAPH_USE_INTERNAL_BLAS=OFF"
    )
}

if (file.exists(lapack_path)) {
    options <- c(options,
        sprintf('-DLAPACK_LIBRARIES="%s"', lapack_path),
        "-DIGRAPH_USE_INTERNAL_LAPACK=OFF"
    )
}

# Forcing vendored builds of everything else.
options <- c(options,
    "-DIGRAPH_USE_INTERNAL_ARPACK=ON",
    "-DIGRAPH_USE_INTERNAL_GLPK=ON",
    "-DIGRAPH_USE_INTERNAL_GMP=ON",
    "-DIGRAPH_USE_INTERNAL_PLFIT=ON"
)

# Skipping the optional dependencies.
options <- c(options,
    "-DIGRAPH_BISON_SUPPORT=OFF",
    "-DIGRAPH_FLEX_SUPPORT=OFF"
)

###################################
######### Running CMake ###########
###################################

build_path <- "_build"

if (!file.exists(build_path)) {
    source_path <- "igraph"
    options <- c(
        options,
        paste0("-DCMAKE_INSTALL_PREFIX=", install_path),
        "-DCMAKE_PROJECT_NAME=Rigraphlib" # set this to prevent CMake from including irrelevant directories.
    )

    if (system2(cmake, c("-S", source_path, "-B", build_path, options)) != 0) {
        stop("failed to configure the igraph library")
    }
}

status <- system2(cmake, c("--build", build_path))
if (status != 0) {
    stop("failed to build the igraph library")
}

if (system2(cmake, c("--install", build_path), stderr=FALSE) != 0) {
    stop("failed to install the igraph library")
}
