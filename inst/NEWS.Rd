\name{Rigraphlib News}
\title{Rigraphlib News}
\encoding{UTF-8}

\section{Version 1.8.0}{\itemize{
\item Explicitly disable openMP support to avoid problematic interactions with R's fork-based parallelization.
This also provides a more consistent experience given that some platforms do not support OpenMP (e.g., Apple clang).
}}
