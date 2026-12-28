\NeedsTeXFormat{LaTeX2e}[1999/12/01]
\ProvidesClass{tfe-eseiaat}[2019/01/25 v1.0, Format LaTeX per al Treball Final d'Estudis de l'ESEIAAT]

\DeclareOption{english}{%
	\AtEndOfClass{%
	    \def\idiomatreball{english}
		\def\nomtreball{Bachelor\ \ Final\ \ Thesis}%
		\def\documentname{Document}%
		\def\autorsingular{Author}%
		\def\autorplural{Authors}%
		\def\supervisorsingular{Supervisor}%
		\def\supervisorplural{Supervisors}%
		\def\tutorsingular{Director}%
		\def\tutorplural{Directors}%
		\def\estudisgreta{Bachelor in Aerospace Technology Engineering}%
		\def\estudisgreti{Bachelor in Industrial Technology Engineering}%
		\def\estudisgreva{Bachelor in Aerospace Vehicle Engineering}%
		\def\theoremname{Theorem}%
 		\def\propname{Proposition}%
 		\def\lemmaname{Lemma}%
 		\def\corname{Corollary}%
 		\def\definname{Definition}%
 		\def\definsname{Definitions}%
 		\def\exemname{Example}%
 		\def\exemsname{Examples}% 
 		\def\remname{Remark}%
 		\def\remsname{Remarks}%
 		\def\proofname{Proof}%
}}
\def\estudis@grau{}
\DeclareOption{GRETI}%
{\AtEndOfClass{%
 \definecolor{colorTFG}{RGB}{79,129,189}
 \definecolor{colorTFGBis}{RGB}{79,129,189}
 \gdef\estudis@grau{\estudisgreti}
}}
\DeclareOption{GRETA}%
{\AtEndOfClass{%
 \definecolor{colorTFG}{RGB}{79,129,189}
 \definecolor{colorTFGBis}{RGB}{79,129,189}
 \gdef\estudis@grau{\estudisgreta}
}}
\DeclareOption{GREVA}%
{\AtEndOfClass{%
 \definecolor{colorTFG}{RGB}{79,129,189}
 \definecolor{colorTFGBis}{RGB}{79,129,189}
 \gdef\estudis@grau{\estudisgreva}
}}

\AtEndOfClass{
  \setmainfont{Erewhon}[
   Scale=1.0,
   UprightFont={*-Regular},
   BoldFont={*-Bold},
   ItalicFont={*-Italic},
   BoldItalicFont={*-BoldItalic},
   SlantedFont={*-RegularSlanted},
   BoldSlantedFont={*-BoldSlanted},
   SmallCapsFont={*-Regular},
   SmallCapsFeatures={Letters=SmallCaps}]
   \setmathfont[BoldFont=Erewhon-Math-Bold]{Erewhon-Math}
   \setmathfont[range={\mathbb},BoldFont={TeX Gyre Pagella Math}]{TeX Gyre Pagella Math}
   \DeclareMicrotypeAlias{Erewhon}{TU}
}
%
% Bibliografia
%
\newif\iftfebibliografia
\tfebibliografiatrue
\DeclareOption{nobiblio}{\tfebibliografiafalse}
%
% Opcions de la font principal
%
\ExecuteOptions{english,GRETI}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{memoir}}
\ProcessOptions*
\LoadClass[a4paper,12pt]{memoir}

\RequirePackage{polyglossia}
\setmainlanguage{english}
\RequirePackage{ifthen}
\RequirePackage{calc}
\RequirePackage[table]{xcolor}
\definecolor{colorTFG}{RGB}{79,129,189}
\definecolor{colorTFGBis}{RGB}{79,129,189}
\RequirePackage[texcoord]{eso-pic}
\RequirePackage{graphicx}
\RequirePackage{amsmath}
\RequirePackage{amsthm}
\RequirePackage{float}
\RequirePackage{fontspec}
\RequirePackage{unicode-math}
\RequirePackage{booktabs}
\RequirePackage{dcolumn}
\RequirePackage[chapter,cachedir=.mintedcache,newfloat=true]{minted}
\RequirePackage{newunicodechar}
\RequirePackage{microtype}
\RequirePackage[nopagecolor=white]{pagecolor}
\RequirePackage{luacode}
\RequirePackage{url}
\Urlmuskip=0mu plus 1mu\relax
\emergencystretch=3em

%
% This document
%
\newif\ifthisdocumentreport
\thisdocumentreportfalse
\newif\ifthisdocumentbudget
\thisdocumentbudgetfalse
\def\thisdocumentname{}
\def\thisdocument#1{\gdef\thisdocumentname{#1}%
\def\myreportname{Report}%
\ifx\thisdocumentname\myreportname \thisdocumentreporttrue \fi%
\def\mybudgetname{Budget}%
\ifx\thisdocumentname\mybudgetname \thisdocumentbudgettrue \fi}

\setsansfont{HelveticaLTStd}[
UprightFont={*-Roman},
BoldFont={*-Bold},
ItalicFont={*-Obl},
BoldItalicFont={*-BoldObl}]
\setmonofont{LucidaTypewriterStd}[
Scale=0.85,
UprightFont={*},
BoldFont={*-Bold},
ItalicFont={*-Obl},
BoldItalicFont={*-BoldObl}]
\newfontfamily{\titlesbf}{HelveticaRoundedLTStd-Bd}
\newfontfamily{\titles}{HelveticaLTStd}
\newfontfamily{\eurosymbol}{EuroSansStd}[
UprightFont={*-Regular},
BoldFont={*-Bold},
ItalicFont={*-Italic},
BoldItalicFont={*-BoldItalic}]

\SetupFloatingEnvironment{listing}{name=Source code}
\SetupFloatingEnvironment{listing}{listname=List of Source Code}
\definecolor{bg}{rgb}{0.99,0.99,0.99}
\setminted{
    style=borland,
    fontfamily=tt,
    fontsize=\fontsize{8pt}{8pt}\selectfont,
    tabsize=3,
    breaklines=true,
    linenos=true
}
%
% Pretty rounded, titled code boxes built on tcolorbox + minted.
% Use inside a `listing' float:  \begin{codebox}{c}{file.c} ... \end{codebox}
% followed by \caption{...} and \label{...}.
%
\RequirePackage[most]{tcolorbox}
\tcbuselibrary{minted}
\definecolor{codeframe}{rgb}{0.20,0.30,0.55}
\definecolor{codeback}{rgb}{0.985,0.985,0.995}
\newtcblisting{codebox}[2]{%
    listing engine=minted,
    minted language=#1,
    minted options={
        fontsize=\fontsize{8pt}{9pt}\selectfont,
        tabsize=3,
        breaklines=true,
        linenos=true,
    },
    listing only,
    enhanced,
    colback=codeback,
    colframe=codeframe,
    coltitle=white,
    fonttitle=\ttfamily\bfseries\footnotesize,
    title=#2,
    arc=3pt,
    boxrule=0.6pt,
    left=8pt, right=6pt, top=2pt, bottom=2pt,
    toptitle=2pt, bottomtitle=2pt,
}
\newcolumntype{.}{D{.}{.}{16}}
\newcommand\email[1]{\gdef\authoremail{#1}}
\def\th@plain{%
  \let\theoremindent\indent
  \thm@headpunct{}
  \thm@headfont{\normalfont\bfseries}
  \thm@notefont{\mdseries\upshape}
  \thm@preskip 20\p@\@plus6\p@
  \thm@postskip 12\p@\@plus6\p@
  \upshape
}
\def\th@definition{%
  \let\theoremindent\indent
  \thm@headpunct{}
  \thm@headfont{\normalfont\bfseries}
  \thm@notefont{\mdseries\upshape}
  \thm@preskip 20\p@\@plus6\p@
  \thm@postskip 12\p@\@plus6\p@
  \upshape
}
\def\th@remark{%
  \let\theoremindent\indent
  \thm@headpunct{}
  \thm@headfont{\normalfont\bfseries}
  \thm@notefont{\mdseries\upshape}
  \thm@preskip 20\p@\@plus6\p@
  \thm@postskip 12\p@\@plus6\p@
  \upshape
}

\newtheorem{theorem}{\theoremname}[chapter]%
\renewcommand{\thetheorem}{\thechapter.\arabic{theorem}}
\newtheorem{proposition}[theorem]{\propname}
\newtheorem{lemma}[theorem]{\lemmaname}
\newtheorem{corollary}[theorem]{\corname}
\theoremstyle{definition}
\newtheorem{remark}[theorem]{\remname}
\newtheorem{remarks}[theorem]{\remsname}
\newtheorem{definition}[theorem]{\definname}
\newtheorem{definitions}[theorem]{\definsname}
\newtheorem{example}[theorem]{\exemname}
\newtheorem{examples}[theorem]{\exemsname}

\makeatletter
\newlength\dlf@normtxtw
\setlength\dlf@normtxtw{\textwidth}
\newsavebox{\feline@chapter}
\newcommand\feline@chapter@marker[1][4cm]{%
 \sbox\feline@chapter{%
 \resizebox{!}{#1}{\fboxsep=1pt%
 \colorbox{colorTFG}{\color{white}\bfseries\sffamily\thechapter}%
 }}%
 \rotatebox{90}{%
   \resizebox{%
     \heightof{\usebox{\feline@chapter}}+\depthof{\usebox{\feline@chapter}}}%
     {!}{\titlesbf\color{colorTFG}\ifthisdocumentreport\@chapapp\else\thisdocumentname\fi}}\quad%
	 \raisebox{\depthof{\usebox{\feline@chapter}}}{\usebox{\feline@chapter}}%
}
\newcommand\feline@chm[1][4cm]{%
	\sbox\feline@chapter{\feline@chapter@marker[#1]}%
	\makebox[0pt][l]{% aka \rlap
		\makebox[1cm][r]{\usebox\feline@chapter}%
	}} 
\makechapterstyle{daleif1}{
	\renewcommand\chapnamefont{\normalfont\Huge\scshape\raggedleft}
    \renewcommand\chaptitlefont{\titlesbf\fontsize{33pt}{33pt}\selectfont\color{colorTFG}}
	\renewcommand\chapternamenum{}
	\renewcommand\printchaptername{}
	\renewcommand\printchapternum{\null\hfill\feline@chm[2.5cm]\par}
	\renewcommand\afterchapternum{\par\vskip\midchapskip}
	\renewcommand\printchaptertitle[1]{\chaptitlefont\raggedleft ##1\par}
}
\makeatother
\chapterstyle{daleif1}

\newcommand{\PreserveBackslash}[1]{\let\temp=\\#1\let\\=\temp}
\let\PBS=\PreserveBackslash
\definecolor{Dark}{gray}{.2}
\definecolor{Medium}{gray}{.6}
\definecolor{Light}{gray}{.8}

\newenvironment{agraiments}
{
  \vspace*{5cm}
  \begin{flushright}
}
{
  \end{flushright}
  \cleardoublepage
}

\makeatletter

\newcommand{\testauthor}{%
	\expandafter\tst@au\@author\and\nil%
}
\def\tst@au#1\and#2\nil{%
	\edef\test{#2}%
	\ifx\test\@empty \textbf{\autorsingular}\else \textbf{\autorplural}\fi%
}
\newcommand\printauthor{%
 {%
   \protected\def\and{and }%
   \testauthor\par
 }
}
\preauthor{%
 \vspace{0cm}\begin{center}
 \lineskip .5em%
 \par
 \begin{tabular}[t]{c}
}
\postauthor{\end{tabular}\par\end{center}}

\newcommand{\testtutor}{%
	\expandafter\tst@tut\@tutor\and\nil%
}
\def\tst@tut#1\and#2\nil{%
	\edef\test{#2}%
	\ifx\test\@empty \textsf{\Large \tutorsingular}\else \textsf{\Large \tutorplural}\fi%
}
\newcommand\printtutor{%
 {%
  \protected\def\and{and }%
  \large \testtutor\par
 }
}
\newcommand{\tutor}[1]{\gdef\@tutor{#1}}%
\newcommand{\@tutor}{\@latex@warning@no@line{No \noexpand\tutor given}}
\addtoiargdef{\tutor}{%
  \begingroup\let\footnote\@gobble}{%
  \begingroup
    \renewcommand{\thanks}[1]{}
    \renewcommand{\and}{\unskip, }
    \renewcommand{\andnext}{\unskip, }
    \renewcommand{\thanksmark}[1]{}
    \renewcommand{\thanksgap}[1]{}
    \protected@xdef\thetutor{#1}
  \endgroup\endgroup}
\newcommand{\pretutor}[1]{\def\@bspretutor{#1}}
\newcommand{\posttutor}[1]{\def\@bsposttutor{#1}}
\pretutor{\vfill\begin{center}
  \titlesbf\fontsize{18pt}{18pt}\selectfont
  \lineskip 0.5em%
  \printtutor\par\vspace*{0.3cm}
  \begin{tabular}[t]{c}}
\posttutor{\end{tabular}\par\end{center}}
\makeatother

\makeatletter
\newcommand{\testsupervisor}{%
	\expandafter\tst@sup\@supervisor\and\nil%
}
\def\tst@sup#1\and#2\nil{%
	\edef\test{#2}%
	\ifx\test\@empty \textbf{\Large \supervisorsingular}\else \textbf{\Large \supervisorplural}\fi%
}
\newcommand\printsupervisor{%
        {%
        \protected\def\and{and }%
        \large \testsupervisor\par}
        }
\newcommand{\supervisor}[1]{\gdef\@supervisor{#1}}%
\newcommand*{\@supervisor}{}
\addtoiargdef{\supervisor}{%
  \begingroup\let\footnote\@gobble}{%
  \begingroup
    \renewcommand{\thanks}[1]{}
    \renewcommand{\and}{\unskip, }
    \renewcommand{\andnext}{\unskip, }
    \renewcommand{\thanksmark}[1]{}
    \renewcommand{\thanksgap}[1]{}
    \protected@xdef\thesupervisor{#1}
  \endgroup\endgroup}
\newcommand{\presupervisor}[1]{\def\@bspresupervisor{#1}}
\newcommand{\postsupervisor}[1]{\def\@bspostsupervisor{#1}}
\presupervisor{\begin{center}
  \Large \lineskip .5em%
  \printsupervisor\par
  \begin{tabular}[t]{c}}
\postsupervisor{\end{tabular}\par\end{center}}
\makeatother

\makeatletter
\renewcommand{\maketitlehookc}{%
  {\@bspretutor \@tutor \@bsposttutor
   \ifx\@supervisor\@empty
	\else{\@bspresupervisor \@supervisor \@bspostsupervisor}
	\fi}%
}
\makeatother

\makeatletter
\renewcommand{\maketitlehooka}{%
\vspace*{-4cm}
\begin{center}
	\begin{tabular}[t]{p{.8\linewidth}}\centering
	\titlesbf\fontsize{30pt}{40pt}\selectfont\estudis@grau
	\end{tabular}
	\vspace{1cm}
\end{center}}

\makeatother
\setlength\droptitle{1.5cm}
\pretitle{\begin{center}\huge\sffamily\begin{tabular}[t]{@{}p{\linewidth}@{}}\centering}
\posttitle{\par\end{tabular}\end{center}}
\predate{\vfill\begin{center}\begin{tabular}[t]
{p{.8\linewidth}}\centering
\titlesbf\fontsize{14.4pt}{20pt}\selectfont
Escola Superior d'Enginyeries Industrial\\
Aeroespacial i Audiovisual de Terrassa\\
\vspace*{1cm}}
\postdate{\par\end{tabular}\end{center}}

\makeatletter
\def\colortitle{black}
\renewcommand{\@maketitle}{%
  \color{\colortitle}
  \let\footnote\@mem@titlefootkill
  \ifdim\pagetotal>\z@
    \newpage
  \fi
  \null
  \vskip 12em%
  \vspace*{\droptitle}
  \maketitlehooka
  {\@bspretitle \titlesbf\fontsize{20pt}{24pt}\selectfont\@title \@bsposttitle}
  \maketitlehookb
  \vskip 1.5cm
  {\@bspreauthor \titles\fontsize{22pt}{22pt}\selectfont \autorsingular \\[4mm] \gdef\authorname{\@author} \titlesbf\fontsize{28pt}{28pt}\selectfont\@author \@bspostauthor}
  \maketitlehookc
  {\@bspredate \titlesbf\fontsize{14.4pt}{20pt}\selectfont\@date \@bspostdate}
  \maketitlehookd
  \par
  \vskip 1.5em}
\makeatother

\newcommand{\titolpagina}{
 \cleardoublepage
 \IfFileExists{copyright.tex}{\input{copyright}}{}
 \cleardoublepage
 \ifthisdocumentreport
 \IfFileExists{abstract.tex}{\input{abstract}}{}
 \IfFileExists{GAI.tex}{\input{GAI}}{}
 \fi
}

\makeatletter
\newcommand{\portada}{%
 \cleardoublepage
 \newpagecolor{white}
 \begin{titlingpage}
  \color{black}%
  \setlength{\parindent}{0pt}\setlength{\parskip}{0pt}%
  \gdef\authorname{\@author}%
  \noindent
  % --- Columna principal: logo, titol i metadades ---
  \begin{minipage}[t][\dimexpr\textheight-20pt\relax][t]{0.84\textwidth}
    % --- Capcalera: logo UPC / ESEIAAT ---
    \vspace*{-1cm}
    \includegraphics[scale=0.55]{eseiaat-blue.pdf}

    % --- Titol del treball: a l'esquerra, en blau i negreta ---
    \vspace{2.4cm}
    {\rmfamily\bfseries\fontsize{24pt}{30pt}\selectfont\color{colorTFG}%
     \raggedright\@title\par}

    % --- Metadades: etiqueta (negre) sobre valor (blau) ---
    \vspace{2.2cm}
    {\rmfamily\fontsize{14pt}{17pt}\selectfont\raggedright
     \textbf{\documentname:}\par\nobreak\vspace{0.25em}{\color{colorTFG}\thisdocumentname}\par\vspace{1.3em}
     \textbf{\autorsingular:}\par\nobreak\vspace{0.25em}{\color{colorTFG}\@author}\par\vspace{1.3em}
     \textbf{\tutorsingular:}\par\nobreak\vspace{0.25em}{\color{colorTFG}\@tutor}\par\vspace{1.3em}
     \textbf{Degree:}\par\nobreak\vspace{0.25em}{\color{colorTFG}\estudis@grau}\par\vspace{1.3em}
     \textbf{Examination session:}\par\nobreak\vspace{0.25em}{\color{colorTFG}\@date}\par}
  \end{minipage}%
  \hfill
  % --- Columna dreta: "BACHELOR FINAL THESIS" en vertical ---
  \begin{minipage}[t][\dimexpr\textheight-20pt\relax][c]{0.1\textwidth}
    \centering
    \rotatebox{90}{\rmfamily\bfseries\fontsize{30pt}{36pt}\selectfont
      \textcolor{black}{\MakeUppercase{Bachelor}}\ \ \textcolor{colorTFG}{\MakeUppercase{Final\ \ Thesis}}}%
  \end{minipage}%
 \end{titlingpage}
 \cleardoublepage
}
\makeatother
\settrims{0pt}{0pt}
\setulmarginsandblock{95pt}{75pt}{*}
\setlrmarginsandblock{75pt}{95pt}{*}
\checkandfixthelayout

\settocdepth{subsection}
\maxtocdepth{subsection}
\maxsecnumdepth{subsection}
\setlength{\parindent}{0pt}
\setlength{\parskip}{10pt plus 2pt minus 2pt}
\setlength{\headwidth}{\textwidth}
\setlength{\headheight}{15pt}
\setlength{\textheight}{22cm}
\makeevenhead{companion}{\normalfont\thepage}{}%
                        {\normalfont\leftmark}
\makeoddhead{companion}{\normalfont\rightmark}{}%
                       {\normalfont\thepage}   
%
% Lists
%
\makeatletter
\def\labelenumi{(\theenumi)}
\def\theenumi{\@alph\c@enumi}
\def\labelenumii{(\theenumii)}
\def\theenumii{\@arabic\c@enumii}
\def\labelenumiii{(\theenumiii)}
\def\theenumiii{\@roman\c@enumiii}
\def\labelenumiv{(\theenumiv)}
\def\theenumiv{\@Alph\c@enumiv}
\def\labelitemi{$\m@th\bullet$}
\def\labelitemii{\bfseries --}
\def\labelitemiii{$\m@th\ast$}
\def\labelitemiv{$\m@th\cdot$}

\settowidth\leftmargini{\labelenumi\hskip\labelsep}%
\advance\leftmargini by 1.2em
\settowidth\leftmarginii{\labelenumii\hskip\labelsep}%
\advance\leftmarginii by 1.2em
\settowidth\leftmarginiii{\labelenumiii\hskip\labelsep}%
\advance\leftmarginiii by 1.2em
\leftmarginv=10pt
\leftmarginiv=10pt
\def\@listI{\leftmargin\leftmargini \parsep 2pt plus 1pt minus 1pt
  \topsep -\parskip\advance\topsep by 4pt\itemsep 5pt plus 1pt minus 1pt
  \listparindent\parindent}
\let\@listi\@listI
\makeatother
%
% Matrices
%
\renewcommand{\matrix}{\begingroup%
\arraycolsep=5pt%
\renewcommand{\arraystretch}{1}%
\hskip -0.5\arraycolsep\array}
\renewcommand{\endmatrix}{\endarray\hskip -0.5\arraycolsep\endgroup}
%
\renewcommand{\pmatrix}{\displaystyle\left(\matrix}
\renewcommand{\endpmatrix}{\endmatrix\right)}
\renewcommand{\vmatrix}{\displaystyle\left|\matrix}
\renewcommand{\endvmatrix}{\endmatrix\right|}
\renewcommand{\bmatrix}{\displaystyle\left[\matrix}
\renewcommand{\endbmatrix}{\endmatrix\right]}
%
% Others
%
\setlength{\abovecaptionskip}{0pt plus 1pt minus 1pt}
% Tables want a little more breathing room between their bottom rule and the
% caption; the global \abovecaptionskip above is kept tight for figures and
% minted listings, so raise it only inside table environments.
\RequirePackage{etoolbox}
\AtBeginEnvironment{table}{\setlength{\abovecaptionskip}{6pt}}
\newcommand{\deufrac}[2]{\scalebox{0.875}{\hbox{\ensuremath{\dfrac{#1}{#2}}}}}
\newcommand{\scalemath}[2]{\scalebox{#1}{\hbox{\ensuremath{#2}}}}
\newcommand{\re}{\operatorname{Re}}
\let\sc\scshape
% Keep URLs small but let them break across lines (a \scalebox box cannot
% break, which produced overfull lines in the bibliography).
\urlstyle{tt}
\renewcommand{\UrlFont}{\small\ttfamily}
\newcommand{\dxdy}{\; dxdy}
\newcommand{\ds}{\; ds}
%
% Clickable table of contents, cross-references and bibliography URLs, kept
% black and unadorned: hidelinks removes the coloured box and colouring, so the
% links read as ordinary black text; linktoc=all makes the whole toc entry
% (text and page number) a link. hyperref is loaded last, after every other
% package; the url font is re-asserted afterwards so it stays small and tt.
\RequirePackage[hidelinks,linktoc=all]{hyperref}
\urlstyle{tt}
\renewcommand{\UrlFont}{\small\ttfamily}
%
% Ela geminada
%
\AtBeginDocument{
\portada
\frontmatter
\titolpagina
% Use the same running-head style (rule + normal-case mark) on the front-matter
% list pages (contents, figures, tables, listings) as on the chapter pages.
\pagestyle{companion}
\clearpage \tableofcontents
\ifthisdocumentreport
\clearpage \listoffigures
\clearpage \listoftables
\clearpage \listoflistings
\fi
% The Budget carries only a List of Tables, generated here in the front
% matter (before \mainmatter) so no blank verso is forced after the Contents.
\ifthisdocumentbudget
\clearpage \listoftables
\fi
\mainmatter\pagestyle{companion}
}
\iftfebibliografia
\AtEndDocument{
\bibliographystyle{siam}
\bibliography{bibliography}
\backmatter
\newpage
}
\fi

\begin{luacode*}
function l_geminada_auto(s)
  s = s:gsub("l·l", "\\lgem ")
  s = s:gsub("L·L", "\\Lgem ")
  return s
end
luatexbase.add_to_callback("process_input_buffer", l_geminada_auto, "l_geminada_auto")
\end{luacode*}
