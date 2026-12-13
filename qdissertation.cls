% qdissertation.cls -- Qyber dissertation class
%
% Engines: pdfLaTeX, XeLaTeX, LuaLaTeX.
% Layout: A4, 12pt, 3cm margins; single line spacing; raggedright (default) or justified;
%   main text 12pt, footnotes and captions at least 11pt. Prefer parenthetical asides;
%   use footnotes only sparingly (e.g. translations, optional clarifications).
% Chapter style: number/letter and title on first line; header has a top bar
%   and "Chapter N" or "Appendix A" label.
%
% SPDX-FileCopyrightText: 2026 Frank Langbein <frank@langbein.org>
% SPDX-License-Identifier: LPPL-1.3c
% This file may be distributed and/or modified under the terms of the
% LaTeX Project Public License (LPPL), version 1.3c.
% The latest version of this license is at https://www.latex-project.org/lppl/
% This work has the LPPL maintenance status `maintained'.
% The Current Maintainer of this work is Frank Langbein <frank@langbein.org>.
% This work consists of this file and the template files in the same distribution.
%
% User commands (set in preamble): \title, \author, \degree, \university, \date;
%   \license{SPDX-ID}, \copyrightholder{}, \licenseyear{} (optional).
% In document: \maketitle{abstract text}; \dedication{text} (optional); \bib{basename} for bibliography.
% Override acronym file: \renewcommand{\qdissertationacronymfile}{yourfile.tex}.

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{qdissertation}[2026/12/11 Qyber dissertation class]

\makeatletter

% ------------------------------------------------------------------------------
% Class options
% ------------------------------------------------------------------------------
% Font: sans (default), serif, or hacker (typewriter/monospace throughout).
% Layout: oneside (default) or twoside for double-sided printing.
% Citation: numeric (default) [1], [1,2] or harvard (Author, 2000).
% Line spacing: single (default); onehalfspacing; linespread115 (1.15) or linespread12 (1.2)
%   for institutions allowing 1.0--1.3
% Alignment: raggedright (default) = ragged-right; justified = fully justified text.
\newif\ifqdissertation@justify
\qdissertation@justifyfalse
\DeclareOption{raggedright}{\qdissertation@justifyfalse}
\DeclareOption{justified}{\qdissertation@justifytrue}

\newif\ifqdissertation@font@sans
\newif\ifqdissertation@font@serif
\newif\ifqdissertation@font@hacker
\newif\ifqdissertation@twoside
\newif\ifqdissertation@cite@harvard

\qdissertation@font@sanstrue
\qdissertation@font@seriffalse
\qdissertation@font@hackerfalse
\qdissertation@twosidefalse
\qdissertation@cite@harvardfalse

\DeclareOption{sans}{%
  \qdissertation@font@sanstrue
  \qdissertation@font@seriffalse
  \qdissertation@font@hackerfalse
}
\DeclareOption{serif}{%
  \qdissertation@font@sansfalse
  \qdissertation@font@seriftrue
  \qdissertation@font@hackerfalse
}
\DeclareOption{hacker}{%
  \qdissertation@font@sansfalse
  \qdissertation@font@seriffalse
  \qdissertation@font@hackertrue
}

\newif\ifqdissertation@noobfuscate
\qdissertation@noobfuscatetrue
\DeclareOption{noobfuscate}{\qdissertation@noobfuscatetrue}
\DeclareOption{obfuscate}{\qdissertation@noobfuscatefalse}

\DeclareOption{harvard}{\qdissertation@cite@harvardtrue}
\DeclareOption{numeric}{\qdissertation@cite@harvardfalse}

\DeclareOption{twoside}{%
  \PassOptionsToClass{twoside}{book}%
  \qdissertation@twosidetrue
}
\DeclareOption{oneside}{%
  \PassOptionsToClass{oneside}{book}%
  \qdissertation@twosidefalse
}

\newif\ifqdissertation@onehalfspacing
\newif\ifqdissertation@linespread
\qdissertation@onehalfspacingfalse
\qdissertation@linespreadfalse
\DeclareOption{single}{\qdissertation@onehalfspacingfalse\qdissertation@linespreadfalse}
\DeclareOption{onehalfspacing}{\qdissertation@onehalfspacingtrue\qdissertation@linespreadfalse}
\DeclareOption{linespread115}{\qdissertation@onehalfspacingfalse\qdissertation@linespreadtrue\def\qdissertation@linespreadval{1.15}}
\DeclareOption{linespread12}{\qdissertation@onehalfspacingfalse\qdissertation@linespreadtrue\def\qdissertation@linespreadval{1.2}}

% Paragraph style: parskip (default) = vertical space between paragraphs; parindent = traditional first-line indent
\newif\ifqdissertation@parindent
\qdissertation@parindentfalse
\DeclareOption{parskip}{\qdissertation@parindentfalse}
\DeclareOption{parindent}{\qdissertation@parindenttrue}

% fullwidth = enable fullwidth environment and figure*/table* (extend into margin)
\newif\ifqdissertation@fullwidth
\qdissertation@fullwidthfalse
\DeclareOption{fullwidth}{\qdissertation@fullwidthtrue}

% italic = chapter, section, subsection and captions in italic (default: bold/roman)
\newif\ifqdissertation@italic
\qdissertation@italicfalse
\DeclareOption{italic}{\qdissertation@italictrue}

\DeclareOption*{\PassOptionsToClass{\CurrentOption}{book}}
% One-sided by default (book itself defaults to twoside); an explicit
% twoside option still wins, as book processes it after oneside.
\PassOptionsToClass{oneside}{book}

\ProcessOptions\relax
\LoadClass[12pt,a4paper]{book}

% Use roman numerals (i, ii, ...) for front matter from the very first page,
% and treat the document as front matter until \mainmatter is called.
% In front matter: sections unnumbered (secnumdepth -1), TOC to chapter level only (tocdepth 0).
% Close LOF/LOT/LOA write streams after .aux was read so \listoffigures etc.\ can read the files.
\AtBeginDocument{%
  \@ifundefined{qdissertation@opened@lof}{}{\immediate\closeout\tf@lof}%
  \@ifundefined{qdissertation@opened@lot}{}{\immediate\closeout\tf@lot}%
  \@ifundefined{qdissertation@opened@loa}{}{\immediate\closeout\tf@loa}%
  % Release the streams: at \end{document} LaTeX writes list entries to any
  % defined \tf@lof etc., and a closed one goes to the terminal and log.
  \global\let\tf@lof\relax
  \global\let\tf@lot\relax
  \global\let\tf@loa\relax
  \@mainmatterfalse
  \pagenumbering{roman}%
  \setcounter{secnumdepth}{-1}%
  \setcounter{tocdepth}{0}%
}
% Avoid a leading empty page: the first \frontmatter (the class already
% starts in front matter) must not \cleardoublepage, which ships any
% material at \begin{document} (e.g. glossary writes) as a page.
\newif\ifqdissertation@firstfrontmatter
\qdissertation@firstfrontmattertrue
\let\qdissertation@orig@frontmatter\frontmatter
\renewcommand{\frontmatter}{%
  \ifqdissertation@firstfrontmatter
    \global\qdissertation@firstfrontmatterfalse
    \@mainmatterfalse
  \else
    \qdissertation@orig@frontmatter
  \fi
}
% Restore section numbering and TOC depth in main matter (no etoolbox here).
\let\qdissertation@orig@mainmatter\mainmatter
\renewcommand{\mainmatter}{%
  \setcounter{secnumdepth}{3}%
  \setcounter{tocdepth}{3}%
  \addtocontents{toc}{\protect\setcounter{tocdepth}{3}}%
  \qdissertation@orig@mainmatter
}

% ------------------------------------------------------------------------------
% Packages (required for class behaviour and layout)
% ------------------------------------------------------------------------------
\RequirePackage{iftex}
\ifPDFTeX
  % LY1 as well, for the one glyph T1 lacks that text uses: the ellipsis
  % (see \textellipsis below). T1, loaded last, stays the default.
  \RequirePackage[LY1,T1]{fontenc}%
  \RequirePackage[utf8]{inputenc}%
  \RequirePackage{lmodern}% Latin Modern as default font when using pdfTeX
\fi

\RequirePackage{fix-cm}% Allow CM to scale to arbitrary sizes if used

% A4 with 2.5cm at the sides (at 12pt about 88 characters a line in sans
% and 83 in serif; 2cm would give 96, past comfortable reading) and 2cm at
% top and bottom: the running head sits in the top margin and the foot is
% empty. The head height is set with the page styles below; heightrounded
% makes the text height a whole number of lines.
\RequirePackage[a4paper,hmargin=2.5cm,top=2cm,bottom=2cm,headsep=24pt,heightrounded]{geometry}

% ------------------------------------------------------------------------------
% Float placement: relaxed so floats sit closer to first reference and full
% float pages are easier. Defaults are conservative (few floats per page, large
% text fraction), which can push figures/tables far away. We allow more floats per
% page and more of a page to be float area so the algorithm places them sooner.
% ------------------------------------------------------------------------------
\renewcommand{\topfraction}{0.9}        % max fraction of page for top floats (default 0.7)
\renewcommand{\bottomfraction}{0.7}     % max fraction for bottom floats (default 0.3)
% At least a tenth of a page with top or bottom floats is text (LaTeX:
% 0.2): at 0.05 the text room, about two lines, could not hold a heading
% with the two lines kept with it, and the page overflowed.
\renewcommand{\textfraction}{0.1}
\renewcommand{\floatpagefraction}{0.8}  % min fraction for a float-only page (default 0.5)
% A page of floats alone starts at the top, with the floats the usual
% \floatsep apart, instead of LaTeX's default of centring them vertically
% and spreading them over the page.
\setlength{\@fptop}{0pt}
\setlength{\@fpsep}{\floatsep}
\setlength{\@fpbot}{0pt plus 1fil}
\setlength{\@dblfptop}{0pt}
\setlength{\@dblfpsep}{\dblfloatsep}
\setlength{\@dblfpbot}{0pt plus 1fil}
\setcounter{topnumber}{4}               % max floats at top of page (default 2)
\setcounter{bottomnumber}{3}            % max floats at bottom (default 1)
\setcounter{totalnumber}{6}             % max total floats on a text page (default 3)
% Many floats waiting at once (a run of [p] figures, say) need more than
% LaTeX's 100 output cycles without a page and its 52 float slots.
\maxdeadcycles=1000
\@ifundefined{extrafloats}{}{\extrafloats{100}}
% One word space after a sentence, as in modern typesetting. It also makes
% every engine break lines alike: the extra space after a full stop
% (\fontdimen7) is 0.4pt in the Type1 Source fonts and 0.8pt in the
% OpenType ones.
\frenchspacing
% Float spacing: LaTeX's at 12pt is 12pt between floats, 20pt between a
% float and the text at the top or bottom of a page, and 14pt around an
% in-text float. The last two are reduced; with no skip below a bottom
% caption (see \belowcaptionskip) they still separate float and text.
\setlength{\floatsep}{12pt plus 2pt minus 2pt}
\setlength{\textfloatsep}{16pt plus 2pt minus 4pt}
\setlength{\intextsep}{12pt plus 2pt minus 2pt}
\setlength{\dblfloatsep}{\floatsep}
\setlength{\dbltextfloatsep}{\textfloatsep}

\RequirePackage{graphicx}% \includegraphics for figures
% ragged2e before amsmath: ragged2e replaces \@arrayparboxrestore and warns
% that "Command \@arrayparboxrestore has changed" if amsmath has already
% extended it; loaded first, amsmath extends ragged2e's version instead.
\ifqdissertation@justify
  % Table cells, parboxes and minipages ragged right even in justified
  % text: their narrow measure leaves justified lines very loose.
  \RequirePackage[raggedrightboxes]{ragged2e}% justified body; package still available for \RaggedRight locally
\else
  \RequirePackage[document]{ragged2e}% \RaggedRight for left-aligned (ragged-right) paragraphs
\fi
\RequirePackage{amsmath,amsfonts,amssymb}% Standard math
\RequirePackage[dvipsnames,svgnames]{xcolor}% Link/cite colours (DarkBlue, DarkGreen); qdissertationlinkblue kept for compatibility
\RequirePackage[tracking]{microtype}% Protrusion, expansion; tracking enables \textls for letterspacing (e.g. \newthought)
\RequirePackage{setspace}% \onehalfspacing
\RequirePackage{etoolbox}% \pretocmd, \patchcmd, \ifstrempty, etc.
\ifqdissertation@fullwidth
  \IfFileExists{changepage.sty}{%
    \RequirePackage[strict]{changepage}%
  }{%
    \IfFileExists{chngpage.sty}{%
      \RequirePackage[strict]{chngpage}%
    }{%
      \PackageWarning{qdissertation}{fullwidth option requires changepage or chngpage; fullwidth disabled}%
      \qdissertation@fullwidthfalse
    }%
  }%
\fi

% When the .aux file is read at \begin{document}, the kernel sets \@writefile to
% \@gobbletwo, so \@writefile{lof}{...} etc.\ are discarded and .lof/.lot/.loa
% are never created. Patch so we write those to the list files; then
% \listoffigures etc.\ can read them and the lists appear.
\newwrite\tf@lof
\newwrite\tf@lot
\newwrite\tf@loa
\long\def\qdissertation@writelist#1#2{%
  \@ifundefined{qdissertation@opened@#1}{%
    \immediate\openout\csname tf@#1\endcsname\jobname.#1
    \expandafter\gdef\csname qdissertation@opened@#1\endcsname{}%
  }{}%
  \immediate\write\csname tf@#1\endcsname{\unexpanded{#2}}%
}
\def\qdissertation@write@lof#1{\qdissertation@writelist{lof}{#1}}
\def\qdissertation@write@lot#1{\qdissertation@writelist{lot}{#1}}
\def\qdissertation@write@loa#1{\qdissertation@writelist{loa}{#1}}
% Only lof/lot/loa get written to list files; toc and others are gobbled (kernel behaviour).
\long\def\qdissertation@writefile#1#2{%
  \edef\qdissertation@write@arg{#1}%
  \ifx\qdissertation@write@arg\qdissertation@lofstr
    \qdissertation@write@lof{#2}%
  \else
    \ifx\qdissertation@write@arg\qdissertation@lotstr
      \qdissertation@write@lot{#2}%
    \else
      \ifx\qdissertation@write@arg\qdissertation@loastr
        \qdissertation@write@loa{#2}%
      \else
        \@gobbletwo{#1}{#2}%
      \fi
    \fi
  \fi
}
\def\qdissertation@lofstr{lof}\def\qdissertation@lotstr{lot}\def\qdissertation@loastr{loa}
\patchcmd{\document}{\let\@writefile\@gobbletwo}{\let\@writefile\qdissertation@writefile}{}{}

% Citations: natbib with options matching class (harvard or numeric)
\ifqdissertation@cite@harvard
  \RequirePackage[authoryear,round,sort&compress,longnamesfirst]{natbib}%
  % Author-year style: (Author, 2000; Author & Coauthor, 2001)
  \bibpunct{(}{)}{;}{a}{,}{,}%
\else
  % Numeric, compressed: [1], [1,2], [1--3]
  \RequirePackage[numbers,sort&compress,square]{natbib}%
  \bibpunct{[}{]}{,}{n}{,}{,}%
\fi
% Between bibliography entries: natbib's default is the list item spacing,
% 10pt at 12pt, close to a blank line.
\setlength{\bibsep}{4pt plus 1pt minus 1pt}
\RequirePackage{xurl}% Allow line breaks in URLs
\RequirePackage{hyperref}% PDF links, bookmarks, and metadata
% breakurl is for DVI output only: with pdfTeX writing PDF, hyperref links
% already break across lines and breakurl only warns that it is not needed.
\ifPDFTeX
  \ifnum\pdfoutput<1
    \RequirePackage[hyphenbreaks]{breakurl}%
  \fi
\fi

% Glossaries: if you define acronyms with \newacronym, a List of Acronyms is
% included in the front matter. Default style: long-short (first use: ``long (short)'',
% later: short). Build (when acronyms are used): pdflatex, then makeglossaries
% (or makeindex), then pdflatex again.
\RequirePackage[acronym,nomain,toc]{glossaries}% nomain: we only use acronyms, not the main glossary
\setacronymstyle{long-short}% First use: full form (abbreviation); later: abbreviation only
\newif\ifqdissertation@hasacronyms
\qdissertation@hasacronymsfalse
\pretocmd{\newacronym}{\global\qdissertation@hasacronymstrue}{}{}
% Acronym file: loaded automatically if it exists. Override with
% \renewcommand{\qdissertationacronymfile}{yourfile.tex} in the preamble.
\newcommand{\qdissertationacronymfile}{acronyms.tex}
% Read at the end of the preamble, so that a document can still change
% \qdissertationacronymfile with \renewcommand after \documentclass.
\AtEndPreamble{%
  \IfFileExists{\qdissertationacronymfile}{\input{\qdissertationacronymfile}}{}%
  \ifqdissertation@hasacronyms
    \makeglossaries
    % All acronyms go into the list. \glsaddall writes to the glossary file;
    % at \begin{document} those writes were material on an otherwise empty
    % page, which a page break before any text (\chapter, a title page)
    % shipped as an empty first page. On the first page they cost nothing.
    \IfFormatAtLeastTF{2020/10/01}%
      {\AddToHook{shipout/firstpage}{\glsaddall}}%
      {\AtBeginDocument{\glsaddall}}%
  \fi
}

% Redirect bare \cite to \citep and emit a warning, so authors use \citep
% (parenthetical) or \citet (narrative) explicitly.
\renewcommand{\cite}{%
  \PackageWarning{qdissertation}{Use \string\citep\space or \string\citet\space instead of \string\cite}%
  \citep
}

% Caption labels set off from the text: "Figure 1." in bold (italic under
% the italic option), the text in the caption font, at least 11pt.
\RequirePackage[font=small,labelsep=period,labelfont=bf]{caption}
\setlength{\abovecaptionskip}{6pt}%
% 6pt between a caption and its figure or table (the caption package puts
% it on the correct side); none on the far side, where the float
% separation already applies.
\setlength{\belowcaptionskip}{0pt}%
\ifqdissertation@italic
  \captionsetup{labelfont=it,textfont=it}%
\fi
\RequirePackage{textcomp}% \textcopyright for copyright page, \textdegree, etc.

% Epigraph: chapter- or section-opening quote. Usage: \epigraph{quote text}{source}
\newcommand{\epigraph}[2]{%
  \par\vspace{1.5\baselineskip}%
  \begin{flushright}%
  \small #1\par
  \vspace{0.5ex}%
  \textit{#2}%
  \end{flushright}%
  \vspace{\baselineskip}%
  \par
}

% Under LuaTeX and XeTeX, a fontspec family of the given font with the given
% features, its NFSS name stored in the macro (for the tabular figures below).
\ExplSyntaxOn
\cs_new_protected:Npn \qdissertation@fontspecfamily #1#2#3
  { \fontspec_set_family:Nnn #1 {#3} {#2} }
\ExplSyntaxOff

% \qdissertation@withlig\setmainfont{name}{features} runs
% \setmainfont{name}[<TeX ligatures>,features], and
% \qdissertation@withligfam\macro{name}{features} runs \qdissertation@fontspecfamily likewise,
% with the features expanded first: they may hold \qdissertation@serifrenderer.
\def\qdissertation@withlig#1#2#3{%
  \edef\qdissertation@tmp{\noexpand#1{\unexpanded{#2}}[\qdissertation@lig,#3]}\qdissertation@tmp}
\def\qdissertation@withligfam#1#2#3{%
  \edef\qdissertation@tmp{\noexpand\qdissertation@fontspecfamily\noexpand#1{\unexpanded{#2}}{\qdissertation@lig,#3}}%
  \qdissertation@tmp}
% TeX ligatures with a straight " (see the font configuration below).
\def\qdissertation@textligatures{%
  \ifluatex
    \directlua{
      local everywhere = { ["*"] = { ["*"] = true } }
      fonts.handlers.otf.addfeature("qtlig", {
        { type = "substitution", features = everywhere, order = { "qtlig" },
          prepend = true, data = { [0x0027] = 0x2019, [0x0060] = 0x2018 } },
        { type = "ligature", features = everywhere, order = { "qtlig" },
          prepend = true, data = {
            [0x2013] = { 0x2D, 0x2D }, [0x2014] = { 0x2D, 0x2D, 0x2D },
            [0x201C] = { 0x60, 0x60 }, [0x201D] = { 0x27, 0x27 },
            [0x00A1] = { 0x21, 0x60 }, [0x00BF] = { 0x3F, 0x60 },
            [0x201E] = { 0x2C, 0x2C }, [0x00AB] = { 0x3C, 0x3C },
            [0x00BB] = { 0x3E, 0x3E } } },
      })
      local direct = node.direct
      local is_char, setchar = direct.is_char, direct.setchar
      local getnext, getdisc = direct.getnext, direct.getdisc
      local disc_t = node.id("disc")
      local trep = { [0x0027] = 0x2019, [0x0060] = 0x2018 }
      local tlig = {
        [0x2013] = { [0x002D] = { char = 0x2014 } },
        [0x002D] = { [0x002D] = { char = 0x2013 } },
        [0x0060] = { [0x0060] = { char = 0x201C } },
        [0x0027] = { [0x0027] = { char = 0x201D } },
        [0x0021] = { [0x0060] = { char = 0x00A1 } },
        [0x003F] = { [0x0060] = { char = 0x00BF } },
        [0x002C] = { [0x002C] = { char = 0x201E } },
        [0x003C] = { [0x003C] = { char = 0x00AB } },
        [0x003E] = { [0x003E] = { char = 0x00BB } } }
      local function proc(head, font)
        local n = head
        while n do
          local c, id = is_char(n, font)
          local rep = c and trep[c]
          if rep then setchar(n, rep)
          elseif id == disc_t then
            local pre, post, replace = getdisc(n)
            proc(pre, font) proc(post, font) proc(replace, font)
          end
          n = getnext(n)
        end
      end
      fonts.constructors.features.otf.register {
        name = "qtlig", default = false,
        description = "TeX ligatures, straight double quote",
        manipulators = { plug = function(tfmdata)
          local characters = tfmdata.characters
          for codepoint, ligatures in next, tlig do
            local char = characters[codepoint]
            if char then char.ligatures = ligatures end
          end
        end },
        processors = { position = 1, plug = proc },
      }
    }%
    \def\qdissertation@lig{Ligatures=TeXOff,RawFeature=+qtlig}%
    % HarfBuzz mode needs luaotfload with luaharfbuzz (TeX Live 2020 on).
    \ifnum\directlua{tex.sprint(luaotfload and luaotfload.harfbuzz and 1 or 0)}=1
      \def\qdissertation@serifrenderer{,Renderer=HarfBuzz}%
    \else
      \def\qdissertation@serifrenderer{}%
      \PackageInfo{qdissertation}{luaotfload has no HarfBuzz: Source Serif in node
        mode, without some kerning pairs after opening quotes}%
    \fi
  \else
    \def\qdissertation@serifrenderer{}%
    \def\qdissertation@lig{Ligatures=TeX}%
    % The mapping is in use if it turns `` into one glyph.
    \IfFontExistsTF{SourceSerif4-Regular.otf}{%
      \font\qdissertation@maptest="[SourceSerif4-Regular.otf]:mapping=qtex-text" at 10pt
      \font\qdissertation@maptestx="[SourceSerif4-Regular.otf]" at 10pt
      \setbox\z@\hbox{\qdissertation@maptest ``}%
      \setbox\tw@\hbox{\qdissertation@maptestx ``}%
      \ifdim\wd\z@<\wd\tw@
        \def\qdissertation@lig{Mapping=qtex-text}%
      \else
        \PackageInfo{qtex}{Mapping qtex-text not found, so XeTeX sets "
          as a closing quote}%
      \fi
    }{}%
  \fi
}

% ------------------------------------------------------------------------------
% Font configuration (depends on class options: sans (default), serif, hacker)
% ------------------------------------------------------------------------------
% Every engine uses the same fonts: the pdfTeX packages below choose the
% OpenType versions through fontspec under LuaTeX and XeTeX, and newtxmath
% or newtxsf sets the mathematics, so fontspec is loaded with no-math.
% (fontspec used to load system fonts by name, "Source Sans Pro" and
% "Source Serif Pro"; Adobe renamed them Source Sans 3 and Source Serif 4,
% so the names were not found and the text fell back to TeX Gyre Heros or
% Termes, with Latin Modern Math.) Only obfuscation, which needs its own font files and is
% LuaLaTeX-only, still sets fonts with fontspec and unicode-math.
\newif\ifqdissertation@obfuscating
\qdissertation@obfuscatingfalse
\ifluatex \ifqdissertation@noobfuscate \else \qdissertation@obfuscatingtrue \fi \fi
\ifqdissertation@obfuscating
  \RequirePackage{fontspec}%
  \defaultfontfeatures{Ligatures=TeX}%
  \IfFileExists{fonts/obfuscate-perm.lua}{%
    \directlua{%
      local perm = dofile("fonts/obfuscate-perm.lua")
      local PUA = 0xE000
      luatexbase.add_to_callback("luaotfload.patch_font", function(tfmdata)
        if not tfmdata or not tfmdata.characters then return end
        if not tfmdata.characters[PUA] then return end
        if tfmdata.characters[0x41] then return end
        tfmdata.embedding = "full"
        tfmdata.qdissertation_obfuscated = true
        for c, off in pairs(perm) do
          local src = PUA + off
          if tfmdata.characters[src] then
            tfmdata.characters[c] = tfmdata.characters[src]
          end
        end
        for c, off in pairs(perm) do
          local slot = PUA + off
          if tfmdata.characters[slot] then
            tfmdata.characters[slot].unicode = slot
            tfmdata.characters[slot].tounicode = slot
          end
        end
      end, "qdissertation_obfuscate_full_embed")
    }%
    \AtBeginDocument{%
      \directlua{%
        local perm = dofile("fonts/obfuscate-perm.lua")
        local PUA = 0xE000
        local hlist_id = node.id("hlist")
        local vlist_id = node.id("vlist")
        local function obfuscate_glyphs(head)
          for n in node.traverse(head) do
            if n.id == node.id("glyph") then
              local tfm = fonts.hashes.identifiers[n.font]
              if tfm and tfm.qdissertation_obfuscated and perm[n.char] then
                n.char = PUA + perm[n.char]
              end
            elseif (n.id == hlist_id or n.id == vlist_id) and n.head then
              obfuscate_glyphs(n.head)
            end
          end
          return head
        end
        luatexbase.add_to_callback("pre_linebreak_filter", obfuscate_glyphs, "qdissertation_obfuscate")
        luatexbase.add_to_callback("pre_output_filter", obfuscate_glyphs, "qdissertation_obfuscate")
      }%
    }%
  }{%
    \PackageError{qdissertation}{%
      Obfuscation requires fonts/obfuscate-perm.lua.\MessageBreak
      Generate it with the build script (see README).%
    }{%
      Then re-run LaTeX.%
    }%
  }%
  \ifqdissertation@font@sans
    \IfFileExists{fonts/sans-obfuscated.otf}{%
      \def\qdissertation@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/sans-obfuscated-Bold.otf}{\g@addto@macro\qdissertation@obf@opts{,BoldFont=sans-obfuscated-Bold}}{}%
      \IfFileExists{fonts/sans-obfuscated-Italic.otf}{\g@addto@macro\qdissertation@obf@opts{,ItalicFont=sans-obfuscated-Italic}}{}%
      \IfFileExists{fonts/sans-obfuscated-BoldItalic.otf}{\g@addto@macro\qdissertation@obf@opts{,BoldItalicFont=sans-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/sans-obfuscated-SmallCaps.otf}{\g@addto@macro\qdissertation@obf@opts{,SmallCapsFont=sans-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/sans-obfuscated-Slanted.otf}{\g@addto@macro\qdissertation@obf@opts{,SlantedFont=sans-obfuscated-Slanted}}{}%
      \setmainfont{sans-obfuscated}[\qdissertation@obf@opts]%
      \setsansfont{sans-obfuscated}[\qdissertation@obf@opts]%
      \setmonofont{sans-obfuscated}[\qdissertation@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qdissertation}{%
        Obfuscation requires fonts/sans-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{%
        Then re-run LaTeX.%
      }%
    }%
  \fi
  \ifqdissertation@font@serif
    \IfFileExists{fonts/serif-obfuscated.otf}{%
      \def\qdissertation@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/serif-obfuscated-Bold.otf}{\g@addto@macro\qdissertation@obf@opts{,BoldFont=serif-obfuscated-Bold}}{}%
      \IfFileExists{fonts/serif-obfuscated-Italic.otf}{\g@addto@macro\qdissertation@obf@opts{,ItalicFont=serif-obfuscated-Italic}}{}%
      \IfFileExists{fonts/serif-obfuscated-BoldItalic.otf}{\g@addto@macro\qdissertation@obf@opts{,BoldItalicFont=serif-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/serif-obfuscated-SmallCaps.otf}{\g@addto@macro\qdissertation@obf@opts{,SmallCapsFont=serif-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/serif-obfuscated-Slanted.otf}{\g@addto@macro\qdissertation@obf@opts{,SlantedFont=serif-obfuscated-Slanted}}{}%
      \setmainfont{serif-obfuscated}[\qdissertation@obf@opts]%
      \setsansfont{serif-obfuscated}[\qdissertation@obf@opts]%
      \setmonofont{serif-obfuscated}[\qdissertation@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qdissertation}{%
        Obfuscation requires fonts/serif-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{%
        Then re-run LaTeX.%
      }%
    }%
  \fi
  \ifqdissertation@font@hacker
    \IfFileExists{fonts/hacker-obfuscated.otf}{%
      \def\qdissertation@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/hacker-obfuscated-Bold.otf}{\g@addto@macro\qdissertation@obf@opts{,BoldFont=hacker-obfuscated-Bold}}{}%
      \IfFileExists{fonts/hacker-obfuscated-Italic.otf}{\g@addto@macro\qdissertation@obf@opts{,ItalicFont=hacker-obfuscated-Italic}}{}%
      \IfFileExists{fonts/hacker-obfuscated-BoldItalic.otf}{\g@addto@macro\qdissertation@obf@opts{,BoldItalicFont=hacker-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/hacker-obfuscated-SmallCaps.otf}{\g@addto@macro\qdissertation@obf@opts{,SmallCapsFont=hacker-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/hacker-obfuscated-Slanted.otf}{\g@addto@macro\qdissertation@obf@opts{,SlantedFont=hacker-obfuscated-Slanted}}{}%
      \setmainfont{hacker-obfuscated}[\qdissertation@obf@opts]%
      \setsansfont{hacker-obfuscated}[\qdissertation@obf@opts]%
      \setmonofont{hacker-obfuscated}[\qdissertation@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qdissertation}{%
        Obfuscation requires fonts/hacker-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{%
        Then re-run LaTeX.%
      }%
    }%
  \fi
  % At the end of the preamble, so that a document's own mathtools comes
  % first, as it must. Latin Modern Math has no bold weight: the bold
  % version (\boldmath, \boldsymbol) emboldens it.
  \AtEndPreamble{%
    \RequirePackage{unicode-math}%
    \setmathfont{Latin Modern Math}[Scale=MatchLowercase]%
    \setmathfont{Latin Modern Math}[Scale=MatchLowercase,version=bold,FakeBold=2]%
  }%
\else
  \ifqdissertation@noobfuscate \else
    \PackageWarningNoLine{qdissertation}{Obfuscation is LuaLaTeX-only; using normal fonts}%
  \fi
  % One set of families in every style and on every engine: Source Serif 4
  % (\rmdefault), Source Sans 3 (\sfdefault) and Inconsolata zi4
  % (\ttdefault); the style only chooses \familydefault. Loading all three
  % keeps \textrm, \textsf and \texttt off Latin Modern.
  \ifPDFTeX\else
    \RequirePackage[no-math]{fontspec}%
    \defaultfontfeatures{Ligatures=TeX}%
  \fi
  % sourcesans and sourceserif replace sourcesanspro and sourceserifpro,
  % which now only warn and load them; older TeX trees have only the old.
  \IfFileExists{sourceserif.sty}%
    {\RequirePackage{sourceserif}}%
    {\RequirePackage{sourceserifpro}}%
  % sourceserif sets \seriesdefault to regular, a series only the Source
  % fonts declare (as an alias of m); zi4, and the Latin Modern a beamer
  % body still has while sourcesans loads, have only m and b.
  \def\seriesdefault{m}\fontseries{m}%
  \IfFileExists{sourcesans.sty}%
    {\RequirePackage[proportional]{sourcesans}}%
    {\RequirePackage{sourcesanspro}}%
  % The inconsolata package is pdfTeX-only; TeX Live ships the same
  % Inconsolata zi4 as OpenType for fontspec. fontspec gives a mono font's
  % word space no stretch or shrink; WordSpace=1 keeps the font's own (the
  % same as pdfTeX's zi4: 3pt and 2pt at 12pt), which justified hacker text
  % needs and which keeps \code spacing the same on every engine.
  %
  % Under LuaTeX and XeTeX the three families are set here rather than by
  % the packages, for two reasons:
  % - TeX ligatures (-- --- `` '' and so on) as under pdfTeX, where " is
  %   the straight quotation mark: fontspec's Ligatures=TeX also turns it
  %   into a closing curly quote. LuaTeX uses the feature qtlig (luaotfload's
  %   tlig without that substitution), XeTeX the mapping qtex-text (TeX
  %   Live's tex-text without it) when it is found, Ligatures=TeX otherwise.
  % - Under LuaTeX, HarfBuzz shapes Source Serif, as under XeTeX: luaotfload's
  %   default node mode leaves out 59 of its kerning pairs after an opening
  %   quote. Source Sans stays in node mode, which kerns it fully; HarfBuzz
  %   there drops hyphenation points ("motiv-ation" for "mo-tiv-a-tion").
  \ifPDFTeX
    \RequirePackage{inconsolata}%
    % Inconsolata has no italic, slanted or small-caps shape: substitute upright,
    % without a font warning, as the fontspec setting below does under LuaTeX
    % and XeTeX.
    % The font definitions are read first, as shapes need a declared family.
    \def\qdissertation@zifour#1#2{%
      \InputIfFileExists{#2zi4.fd}{}{}%
      \@ifundefined{#1+zi4}{}{%
        \DeclareFontShape{#1}{zi4}{m}{it}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{m}{sl}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{it}{<->ssub*zi4/b/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{sl}{<->ssub*zi4/b/n}{}%
        \DeclareFontShape{#1}{zi4}{m}{sc}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{sc}{<->ssub*zi4/b/n}{}}}%
    \qdissertation@zifour{T1}{t1}\qdissertation@zifour{OT1}{ot1}\qdissertation@zifour{LY1}{ly1}%
  \else
    \qdissertation@textligatures
    \defaultfontfeatures{}%
    \IfFontExistsTF{SourceSerif4-Regular.otf}{%
      \qdissertation@withlig\setmainfont{SourceSerif4}{Extension=.otf,
        UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
        BoldItalicFont=*-BoldIt,Numbers={Proportional,Lining}\qdissertation@serifrenderer}%
    }{}%
    \IfFontExistsTF{SourceSans3-Regular.otf}{%
      \qdissertation@withlig\setsansfont{SourceSans3}{Extension=.otf,
        UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
        BoldItalicFont=*-BoldIt,Numbers={Proportional,Lining}}%
    }{}%
    \qdissertation@withlig\setmonofont{Inconsolatazi4}{Extension=.otf,
      UprightFont=*-Regular,BoldFont=*-Bold,ItalicFont=*-Regular,
      BoldItalicFont=*-Bold,SlantedFont=*-Regular,BoldSlantedFont=*-Bold,
      SmallCapsFont=*-Regular,WordSpace=1}%
    % A document's own fontspec families keep fontspec's usual default.
    \defaultfontfeatures{Ligatures=TeX}%
  \fi
  \ifqdissertation@font@sans \renewcommand{\familydefault}{\sfdefault}\fi
  \ifqdissertation@font@serif \renewcommand{\familydefault}{\rmdefault}\fi
  \ifqdissertation@font@hacker \renewcommand{\familydefault}{\ttdefault}\fi
  % Figures: proportional in running text, tabular (every digit one width)
  % where digits must align: tables, lists of contents and formulas. The
  % tabular families are the Type1 TLF versions under pdfTeX and fontspec
  % families of the same files with Numbers=Tabular otherwise.
  \edef\qdissertation@prop@rm{\rmdefault}%
  \edef\qdissertation@prop@sf{\sfdefault}%
  \let\qdissertation@tab@rm\qdissertation@prop@rm
  \let\qdissertation@tab@sf\qdissertation@prop@sf
  \ifPDFTeX
    \IfFileExists{T1SourceSerifFour-TLF.fd}{\def\qdissertation@tab@rm{SourceSerifFour-TLF}}{}%
    \IfFileExists{T1SourceSansThree-TLF.fd}{\def\qdissertation@tab@sf{SourceSansThree-TLF}}{}%
  \else
    \qdissertation@withligfam\qdissertation@tab@rm{SourceSerif4}{Extension=.otf,
      UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
      BoldItalicFont=*-BoldIt,Numbers={Lining,Tabular}\qdissertation@serifrenderer}%
    \qdissertation@withligfam\qdissertation@tab@sf{SourceSans3}{Extension=.otf,
      UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
      BoldItalicFont=*-BoldIt,Numbers={Lining,Tabular}}%
  \fi
  % Mathematics: newtxmath with its serif italic letters under serif, and
  % newtxsf with sans italic letters and Greek under sans and hacker.
  \ifqdissertation@font@serif
    \RequirePackage{newtxmath}%
  \else
    \IfFileExists{newtxsf.sty}%
      {\RequirePackage{newtxsf}}%
      {\RequirePackage{newtxmath}}%
  \fi
  % Digits, operator names (\sin, \log) and the alphabets \mathrm,
  % \mathbf, \mathit, \mathsf and \mathtt come from the text families,
  % so that a digit in a formula is the digit of the surrounding text.
  % They use the Type1 OT1 versions of the same fonts on every engine:
  % OT1 is the encoding newtxmath's accents and upright Greek expect, and
  % the fontspec families under LuaTeX and XeTeX exist in TU only.
  \IfFileExists{OT1SourceSansThree-TLF.fd}%
    {\def\qdissertation@math@sf{SourceSansThree-TLF}}%
    {\def\qdissertation@math@sf{SourceSansPro-TLF}}%
  \IfFileExists{OT1SourceSerifFour-TLF.fd}%
    {\def\qdissertation@math@rm{SourceSerifFour-TLF}}%
    {\def\qdissertation@math@rm{SourceSerifPro-LF}}%
  \def\qdissertation@math@tt{zi4}%
  \ifqdissertation@font@sans \let\qdissertation@math@body\qdissertation@math@sf \let\qdissertation@math@it\qdissertation@math@sf \fi
  \ifqdissertation@font@serif \let\qdissertation@math@body\qdissertation@math@rm \let\qdissertation@math@it\qdissertation@math@rm \fi
  % Inconsolata has no italic: \mathit under hacker is Source Sans italic.
  \ifqdissertation@font@hacker \let\qdissertation@math@body\qdissertation@math@tt \let\qdissertation@math@it\qdissertation@math@sf \fi
  \DeclareSymbolFont{operators}{OT1}{\qdissertation@math@body}{m}{n}%
  \SetSymbolFont{operators}{bold}{OT1}{\qdissertation@math@body}{b}{n}%
  \DeclareSymbolFontAlphabet{\mathrm}{operators}%
  \DeclareMathAlphabet{\mathbf}{OT1}{\qdissertation@math@body}{b}{n}%
  \DeclareMathAlphabet{\mathit}{OT1}{\qdissertation@math@it}{m}{it}%
  \SetMathAlphabet{\mathit}{bold}{OT1}{\qdissertation@math@it}{b}{it}%
  \DeclareMathAlphabet{\mathsf}{OT1}{\qdissertation@math@sf}{m}{n}%
  \SetMathAlphabet{\mathsf}{bold}{OT1}{\qdissertation@math@sf}{b}{n}%
  \DeclareMathAlphabet{\mathtt}{OT1}{\qdissertation@math@tt}{m}{n}%
  \SetMathAlphabet{\mathtt}{bold}{OT1}{\qdissertation@math@tt}{b}{n}%
  % newtxmath defines \openbox (its end-of-proof square); amsthm defines the
  % same name with \newcommand and stops with "Command \openbox already
  % defined" in any document that loads it. Release the name for amsthm.
  \@ifundefined{openbox}{}{\let\openbox\relax}%
\fi

% Tabular figures: the roman and sans families become their tabular
% versions, and the current font follows if it is one of them (typewriter
% is tabular already). Local to the group it is used in.
\@ifundefined{qdissertation@tab@sf}{\let\qdissertation@tabularfigures\relax}{%
  \def\qdissertation@tabularfigures{%
    \let\rmdefault\qdissertation@tab@rm
    \let\sfdefault\qdissertation@tab@sf
    \edef\qdissertation@curfam{\f@family}%
    \ifx\qdissertation@curfam\qdissertation@prop@rm \fontfamily{\qdissertation@tab@rm}\selectfont\fi
    \ifx\qdissertation@curfam\qdissertation@prop@sf \fontfamily{\qdissertation@tab@sf}\selectfont\fi
  }%
}
\AtBeginEnvironment{tabular}{\qdissertation@tabularfigures}
\AtBeginEnvironment{tabular*}{\qdissertation@tabularfigures}
\AtBeginEnvironment{tabularx}{\qdissertation@tabularfigures}
\AtBeginEnvironment{longtable}{\qdissertation@tabularfigures}
\AtBeginEnvironment{tblr}{\qdissertation@tabularfigures}
\AtBeginEnvironment{longtblr}{\qdissertation@tabularfigures}
\AtBeginEnvironment{talltblr}{\qdissertation@tabularfigures}
% (After \makeatletter: parskip later patches \@starttoc at "\begingroup \makeatletter".)
\patchcmd{\@starttoc}{\makeatletter}{\makeatletter\qdissertation@tabularfigures}{}{}

% Small caps and emphasis under the hacker option: Inconsolata (zi4) has no
% small caps and no italic or slanted shape, so \scshape and \itshape fall
% back to upright with a font warning, and \emph is invisible. The class's
% own small caps use \qdissertation@scshape, which is upright under hacker; emphasis
% is bold there.
\ifqdissertation@font@hacker
  \let\qdissertation@scshape\upshape
  \IfFormatAtLeastTF{2020/10/01}{\DeclareEmphSequence{\bfseries}}{}%
\else
  \let\qdissertation@scshape\scshape
\fi

% Typewriter hyphenation. The typewriter fonts are declared with \hyphenchar
% -1, so a long \texttt word cannot break and runs into the margin. The
% selectfont hook enables hyphenation for whichever typewriter font is
% selected, at any size (kernel 2021-06 or later). Not under the hacker
% option, whose body font is typewriter.
\ifqdissertation@font@hacker\else
  \def\qdissertation@tthyphen{%
    \edef\qdissertation@curfamily{\f@family}%
    \edef\qdissertation@ttfamily{\ttdefault}%
    \ifx\qdissertation@curfamily\qdissertation@ttfamily
      \hyphenchar\font=\defaulthyphenchar
    \fi
  }
  \IfFormatAtLeastTF{2021/06/01}{\AddToHook{selectfont}{\qdissertation@tthyphen}}{}%
\fi

% Under the hacker option the body font is typewriter, and with \hyphenchar
% -1 a line cannot break even at an explicit hyphen: a compound such as
% Attribution-NonCommercial-ShareAlike ran into the margin. The hyphen
% character is set for the typewriter fonts as above, so explicit hyphens
% break, and \hyphenpenalty 10000 still keeps words from being hyphenated.
\ifqdissertation@font@hacker
  \def\qdissertation@tthyphen{%
    \edef\qdissertation@curfamily{\f@family}%
    \edef\qdissertation@ttfamily{\ttdefault}%
    \ifx\qdissertation@curfamily\qdissertation@ttfamily
      \hyphenchar\font=\defaulthyphenchar
    \fi
  }
  \IfFormatAtLeastTF{2021/06/01}{\AddToHook{selectfont}{\qdissertation@tthyphen}}{}%
  \hyphenpenalty=10000
\fi

% ------------------------------------------------------------------------------
% Layout defaults for the Qyber dissertation class
% ------------------------------------------------------------------------------
\ifqdissertation@onehalfspacing
  \onehalfspacing
\else
  \ifqdissertation@linespread
    \linespread{\qdissertation@linespreadval}%
  \else
    \singlespacing
  \fi
\fi
% ragged2e set its stretch (2em) when it loaded, in the font current then:
% Latin Modern, whose em at 12pt is 11.75pt as Type1 and 12pt as OpenType.
% Set in the body font, every engine gets the same.
\begingroup
  \normalfont
  \global\CenteringLeftskip\z@\@plus2em
  \global\RaggedLeftLeftskip\z@\@plus2em
  \global\CenteringRightskip\z@\@plus2em
  \global\RaggedRightRightskip\z@\@plus2em
\endgroup
\ifqdissertation@justify\else \RaggedRight\fi
% Emergency stretch, the extra stretch of TeX's last pass, is 3em. In
% ragged-right text a larger value (20em was tried) makes very short lines
% almost free, so TeX ended lines early before long identifiers rather than
% break them where \code allows; 3em breaks them and still lets a line end
% before an unbreakable \verb.
\emergencystretch=3em
% Tolerance 1000 rather than 200: a line may end well short (ragged right)
% or be loosely spaced (justified) where the alternative is a line running
% into the margin, as before a long formula or identifier; such lines stay
% expensive, so ordinary paragraphs break as before.
\tolerance=1000
% Pages end where their text ends; two-sided documents would otherwise
% stretch the space on every page to the same height (\flushbottom).
\raggedbottom

% Tight list style: smaller margins and label separation
\setlength{\leftmargini}{1pc}
\setlength{\leftmarginii}{1pc}
\setlength{\leftmarginiii}{1pc}
\setlength{\leftmarginiv}{1pc}
\setlength{\leftmarginv}{1pc}
\setlength{\leftmarginvi}{1pc}
\setlength{\labelsep}{0.5pc}
\setlength{\labelwidth}{\leftmargini}
\addtolength{\labelwidth}{-\labelsep}

% Quote environments: smaller type and indents
\renewenvironment{verse}
 {\let\\\@centercr
  \list{}{\itemsep \z@
  \itemindent -1pc%
  \listparindent\itemindent
  \rightmargin \leftmargin
  \advance\leftmargin 1pc}%
  \small%
  \item\relax}
 {\endlist}
\renewenvironment{quotation}
 {\list{}{\listparindent 1pc%
  \itemindent \listparindent
  \rightmargin \leftmargin
  \parsep \z@ \@plus\p@}%
  \small%
  \item\relax\noindent\ignorespaces}
 {\endlist}
\renewenvironment{quote}
 {\list{}{\rightmargin\leftmargin}%
  \small%
  \item\relax}
 {\endlist}

% Paragraph style: parskip (default) or parindent
\ifqdissertation@parindent
  \setlength{\parindent}{1em}%
  \setlength{\parskip}{0pt}%
  % Not through \RaggedRightParindent: ragged2e applies \RaggedRight in every
  % parbox, minipage and float, so every caption line would be indented and
  % overrun. Set the body indent after ragged2e's \begin{document} hook,
  % which sets \parindent to \RaggedRightParindent (0).
  \AtBeginDocument{\setlength{\parindent}{1em}}%
\else
  \RequirePackage{parskip}%
  % parskip puts a full paragraph gap (\parsep = \parskip) between list
  % items. Items are \itemsep + \parsep apart, so a negative \itemsep of
  % half the gap sets items a quarter line apart while paragraphs within an
  % item keep the full gap.
  \def\@listI{\leftmargin\leftmargini
    \topsep\z@ \parsep\parskip \itemsep-.5\parskip}%
  \let\@listi\@listI
  \@listi
  \def\@listii{\leftmargin\leftmarginii
    \labelwidth\leftmarginii\advance\labelwidth-\labelsep
    \topsep\z@ \parsep\parskip \itemsep-.5\parskip}%
  \def\@listiii{\leftmargin\leftmarginiii
    \labelwidth\leftmarginiii\advance\labelwidth-\labelsep
    \topsep\z@ \parsep\parskip \itemsep-.5\parskip}%
\fi

% ------------------------------------------------------------------------------
% Full-width content (when option fullwidth is set): fullwidth env and
% fullwidthfigure/fullwidthtable floats (extend into margin via adjustwidth).
% ------------------------------------------------------------------------------
% The overhang each side. Settable by the document through
% \setfullwidthoverhang; the page has 2.5cm side margins, so the default
% 2cm leaves 5mm to the paper edge. The overhang in force is clamped where
% it is used: full-width content keeps at least \qdissertation@fullwidth@edge to the
% paper edge on every side margin (both pages of a two-sided layout), and a
% larger request is reduced, with one warning.
\newlength{\qdissertation@fullwidth@overhang}
\setlength{\qdissertation@fullwidth@overhang}{2cm}
\newcommand{\setfullwidthoverhang}[1]{%
  \setlength{\qdissertation@fullwidth@overhang}{#1}%
}
\newlength{\qdissertation@fullwidth@edge}
\setlength{\qdissertation@fullwidth@edge}{3mm}
\newlength{\qdissertation@fullwidth@use}
\newlength{\qdissertation@fullwidth@room}
\newif\ifqdissertation@fullwidth@warned
\newcommand{\qdissertation@fullwidth@limit}[1]{%
  \setlength{\qdissertation@fullwidth@room}{\dimexpr #1-\qdissertation@fullwidth@edge\relax}%
  \ifdim\qdissertation@fullwidth@room<\z@ \setlength{\qdissertation@fullwidth@room}{\z@}\fi
  \ifdim\qdissertation@fullwidth@room<\qdissertation@fullwidth@use
    \ifqdissertation@fullwidth@warned\else
      \ClassWarningNoLine{qdissertation}{Full-width overhang \the\qdissertation@fullwidth@overhang\space
        reduced to \the\qdissertation@fullwidth@room, to keep \the\qdissertation@fullwidth@edge\space
        to the paper edge}%
      \global\qdissertation@fullwidth@warnedtrue
    \fi
    \setlength{\qdissertation@fullwidth@use}{\qdissertation@fullwidth@room}%
  \fi
}
\newcommand{\qdissertation@fullwidth@clamp}{%
  \setlength{\qdissertation@fullwidth@use}{\qdissertation@fullwidth@overhang}%
  \qdissertation@fullwidth@limit{\dimexpr 1in+\hoffset+\oddsidemargin\relax}%
  \qdissertation@fullwidth@limit{\dimexpr\paperwidth-1in-\hoffset-\oddsidemargin-\textwidth\relax}%
  \if@twoside
    \qdissertation@fullwidth@limit{\dimexpr 1in+\hoffset+\evensidemargin\relax}%
    \qdissertation@fullwidth@limit{\dimexpr\paperwidth-1in-\hoffset-\evensidemargin-\textwidth\relax}%
  \fi
}
\ifqdissertation@fullwidth
  \RequirePackage{varwidth}
  % A full-width float's caption takes the width of its content, not of the
  % widened float: the body is first set at its natural width with captions,
  % labels, notes and counter steps switched off, and the caption width is
  % that width, but never less than \textwidth, as in an ordinary float. The
  % body is read as an argument, so it cannot contain verbatim material.
  \newsavebox{\qdissertation@fullwidth@box}
  \newlength{\qdissertation@fullwidth@capwidth}
  \newcommand{\qdissertation@fullwidth@nocaption}[2][]{}
  \newcommand{\qdissertation@fullwidth@measure}[1]{%
    \begingroup
      \renewcommand{\caption}{\@ifstar\qdissertation@fullwidth@nocaption\qdissertation@fullwidth@nocaption}%
      \let\label\@gobble
      \renewcommand{\footnote}[2][]{}%
      \renewcommand{\footnotemark}[1][]{}%
      \let\index\@gobble
      \let\stepcounter\@gobble
      \let\refstepcounter\@gobble
      \let\addcontentsline\@gobblethree
      \sbox{\qdissertation@fullwidth@box}{\begin{varwidth}{\linewidth}#1\end{varwidth}}%
      \global\qdissertation@fullwidth@capwidth=\wd\qdissertation@fullwidth@box
    \endgroup
    \ifdim\qdissertation@fullwidth@capwidth<\textwidth
      \setlength{\qdissertation@fullwidth@capwidth}{\textwidth}%
    \fi
  }
  \newenvironment{fullwidth}{%
    \qdissertation@fullwidth@clamp
    \begin{adjustwidth}{-\qdissertation@fullwidth@use}{-\qdissertation@fullwidth@use}%
  }{%
    \end{adjustwidth}%
  }
  \NewDocumentEnvironment{fullwidthfigure}{O{htbp} +b}{%
    \begin{figure}[#1]%
    \qdissertation@fullwidth@clamp
    \begin{adjustwidth}{-\qdissertation@fullwidth@use}{-\qdissertation@fullwidth@use}%
    \centering
    \qdissertation@fullwidth@measure{#2}%
    \captionsetup{width=\qdissertation@fullwidth@capwidth}%
    #2%
    \end{adjustwidth}%
    \end{figure}%
  }{}
  \NewDocumentEnvironment{fullwidthtable}{O{htbp} +b}{%
    \begin{table}[#1]%
    \qdissertation@fullwidth@clamp
    \begin{adjustwidth}{-\qdissertation@fullwidth@use}{-\qdissertation@fullwidth@use}%
    \centering
    \qdissertation@fullwidth@measure{#2}%
    \captionsetup{width=\qdissertation@fullwidth@capwidth}%
    #2%
    \end{adjustwidth}%
    \end{table}%
  }{}
\else
  % Without the option -- or when changepage is unavailable, which
  % disables it above -- these must still exist, or a document that uses
  % them stops with "Environment fullwidthtable undefined" rather than
  % simply losing the overhang. Degrade to ordinary floats.
  \newenvironment{fullwidth}{\begingroup}{\endgroup}
  \newenvironment{fullwidthfigure}[1][htbp]{%
    \begin{figure}[#1]%
    \centering
  }{%
    \end{figure}%
  }
  \newenvironment{fullwidthtable}[1][htbp]{%
    \begin{table}[#1]%
    \centering
  }{%
    \end{table}%
  }
\fi

% ------------------------------------------------------------------------------
% \newthought and letterspacing
% ------------------------------------------------------------------------------
\newskip\qdissertation@newthoughtskip
\setlength{\qdissertation@newthoughtskip}{1.0\baselineskip plus 0.5ex minus 0.2ex}
% The letterspaced phrase of \newthought sits in a box whose width is the
% same on every engine: its unspaced width plus 0.05em between characters.
% microtype letterspaces differently under pdfTeX, LuaTeX and XeTeX (up to
% 0.6pt a word), which changed how the rest of the paragraph broke.
\ExplSyntaxOn
\cs_new_protected:Npn \qdissertation@lsbox #1
  {
    \hbox_set:Nn \l_tmpa_box { \qdissertation@scshape #1 }
    \dim_set:Nn \l_tmpa_dim
      { \box_wd:N \l_tmpa_box + 0.05em * ( \str_count:n {#1} - 1 ) }
    \makebox [ \l_tmpa_dim ] [ l ] { \textls[50]{ \qdissertation@scshape #1 } }
  }
\ExplSyntaxOff
\@ifundefined{textls}{%
\PackageWarning{qdissertation}{textls (microtype) not available; small caps without letterspacing}%
\newcommand{\newthought}[1]{\par\vspace{\qdissertation@newthoughtskip}\noindent\textsc{#1}}%
}{%
\newcommand{\newthought}[1]{\par\vspace{\qdissertation@newthoughtskip}\noindent\qdissertation@lsbox{#1}}%
}%

% ------------------------------------------------------------------------------
% Section/subsection: compact spacing and [hang] (titlesec); optional italic
% ------------------------------------------------------------------------------
\RequirePackage{titlesec}%
\ifqdissertation@italic
  \titleformat{\section}[hang]{\normalfont\Large\itshape\raggedright}{\thesection}{1em}{}%
  \titleformat{\subsection}[hang]{\normalfont\large\itshape\raggedright}{\thesubsection}{1em}{}%
\else
  \titleformat{\section}[hang]{\normalfont\Large\bfseries\raggedright}{\thesection}{1em}{}%
  \titleformat{\subsection}[hang]{\normalfont\large\bfseries\raggedright}{\thesubsection}{1em}{}%
\fi
\titlespacing*{\section}{0pt}{3.5ex plus 1ex minus .2ex}{2.3ex plus .2ex}%
\titlespacing*{\subsection}{0pt}{3.25ex plus 1ex minus .2ex}{1.5ex plus .2ex}%
% Front matter wrappers, defined after titlesec: titlesec warns "Non standard
% sectioning command" for commands redefined before it is loaded.
% A front-matter \section is unnumbered (secnumdepth -1) and so sets no
% anchor of its own; \phantomsection gives its bookmark one, instead of
% hyperref warning that it shares its chapter's anchor.
\let\qdissertation@orig@section\section
\renewcommand{\section}{%
  \if@mainmatter\else\phantomsection\fi
  \qdissertation@orig@section
}
% Discourage \subsection and below in front matter (warn if used).
\let\qdissertation@orig@subsection\subsection
\renewcommand{\subsection}{%
  \if@mainmatter\else\ifqdissertation@inappendix\else
    \PackageWarning{qdissertation}{Do not use \string\subsection\space in front matter; use \string\section\space only}%
  \fi\fi
  \qdissertation@orig@subsection
}
\let\qdissertation@orig@subsubsection\subsubsection
\renewcommand{\subsubsection}{%
  \if@mainmatter\else\ifqdissertation@inappendix\else
    \PackageWarning{qdissertation}{Do not use \string\subsubsection\space in front matter; use \string\section\space only}%
  \fi\fi
  \qdissertation@orig@subsubsection
}
% Compact display spacing. \normalsize resets the display skips, and it runs
% at \begin{document} and after every size change, so they are added to its
% internal definition (\normalsize<space>, the robust command's body).
\expandafter\g@addto@macro\csname normalsize\space\endcsname{%
  \abovedisplayskip 6\p@ \@plus2\p@ \@minus4\p@
  \belowdisplayskip 6\p@ \@plus2\p@ \@minus4\p@
}%
\normalsize

% With parindent, LaTeX already leaves the first paragraph after a heading
% unindented. (A patch adding \noindent to \@afterheading started an empty
% paragraph after every heading: extra space before a following heading or
% list, and a lost \nobreak.)

% Footnote rule: thin rule and spacing above footnotes
% Its height must net to zero (as LaTeX's does): the output routine does not
% budget for it, and extra height made pages with footnotes overfull.
\renewcommand{\footnoterule}{%
  \kern-3\p@
  \hrule width 0.4\columnwidth height 0.4pt
  \kern 2.6\p@
}

% At document start: ensure footnotes/captions stay at least 11pt (\small);
% if \license was set, load qdissertation-licenses.tex for full license text in the
% License chapter (optional; copy from package into your project).
\AtBeginDocument{%
  % \small, used for footnotes, captions and the bibliography, is 10.95pt at
  % 12pt: under the 11 point (11bp, 11.04pt) a word processor means, which
  % thesis rules such as Cardiff's set as the minimum. Make it 11bp.
  \def\qdissertation@smallsize{11.04}%
  \expandafter\patchcmd\csname small\space\endcsname{\@xipt}{\qdissertation@smallsize}{}%
    {\ClassWarningNoLine{qdissertation}{Could not set \string\small\space to 11bp}}%
  \renewcommand{\footnotesize}{\small}%
  \ifqdissertation@license
    \InputIfFileExists{qdissertation-licenses.tex}{}{}%
  \fi
}

\microtypesetup{final,protrusion=true,nopatch=footnote}%
% No automatic letterspacing of small caps: microtype letterspaces
% differently under each engine, which changed line breaks. \textls (the
% running heads, \newthought) still letterspaces.
\microtypesetup{tracking=false}%
% The ellipsis glyph under pdfTeX too (from the LY1 font of the same
% family), rather than three spaced full stops: the same width as under
% LuaTeX and XeTeX, which take it from the OpenType font.
\ifPDFTeX
  \DeclareTextCommand{\textellipsis}{T1}{{\fontencoding{LY1}\selectfont\char133}}
\fi
% Font expansion only serves justification. In ragged-right text it leaves
% lines a fraction of a point over the measure (overfull \hbox, 0.1-0.3pt,
% in most paragraphs), so it is enabled for justified text only.
%
% ragged2e fixes the interword space (\spaceskip) and gives the right margin
% 2em of stretch, so an "underfull" ragged line is only a shorter line, with
% no stretched spaces. Its badness reaches 10000 only for a line about 9em
% short, a quarter of the measure; \hbadness 9999 reports just those, and
% boxes with no stretch at all, rather than every line that ends early
% before a long word.
% The obfuscated fonts hold permuted glyphs and no accented letters:
% protrusion, set per character, would move the wrong shapes and warns for
% every accented letter in microtype's lists.
\ifqdissertation@obfuscating \microtypesetup{protrusion=false}\fi
\ifqdissertation@justify
  \ifXeTeX\else \microtypesetup{expansion=true}\fi
\else
  \microtypesetup{expansion=false}%
  \hbadness=9999
\fi

\hypersetup{
  unicode=true,
  breaklinks=true,
  colorlinks=true,
  linkcolor=DarkBlue,
  citecolor=DarkGreen,
  urlcolor=DarkBlue,
  filecolor=DarkBlue,
  menucolor=DarkBlue
}
% \href text in DarkBlue (urlcolor); \url text in DarkGreen through \UrlFont.
% \href is not redefined: a redefinition reads the URL as an ordinary
% argument, and # or % in it then fails.

\def\UrlFont{\ttfamily\color{DarkGreen}}%

% ------------------------------------------------------------------------------
% Page style (headers and footers)
% ------------------------------------------------------------------------------

\RequirePackage{fancyhdr}

% Thin rule on plain pages; thick rule on chapter opening pages (behind chapter label)
\newlength{\qdissertation@headruleheight}
\newlength{\qdissertation@headruleheight@thick}
\setlength{\qdissertation@headruleheight}{0.4pt}
\setlength{\qdissertation@headruleheight@thick}{3.2pt}

% The head height (it holds the chapter bar) through geometry, so that the
% text block keeps its margins.
\geometry{headheight=32pt}

% No header/footer or rules (e.g. title page, abstract)
\fancypagestyle{empty}{%
  \fancyhf{}%
  \renewcommand{\headrulewidth}{0pt}%
  \renewcommand{\footrulewidth}{0pt}%
}

% Running heads: mark (left) in small caps; page number (right). Twoside: mark inner, page outer.
% Plain: thin rule only (used on all non--chapter-start pages).
\fancypagestyle{plain}{%
  \fancyhf{}%
  \ifqdissertation@twoside
    \fancyhead[LE,RO]{\thepage}%
    \fancyhead[LO,RE]{\textls[50]{\qdissertation@scshape\leftmark}}%
  \else
    \fancyhead[L]{\textls[50]{\qdissertation@scshape\leftmark}}%
    \fancyhead[R]{\thepage}%
  \fi
  \renewcommand{\headrulewidth}{\qdissertation@headruleheight}%
}

% Chapter start pages that use plain header (front matter, starred chapters, non-appendix back matter):
% same header as plain but thick rule on right, no label text.
% Chapter opening pages carry only the page number above the rule: the
% chapter title is on the page. The bar (and the chapter label) hang below
% the rule in a box of no height, so the page number stands exactly where
% the running head stands on every other page.
\fancypagestyle{plainchapter}{%
  \fancyhf{}%
  \ifqdissertation@twoside
    \fancyhead[LE,RO]{\thepage}%
  \else
    \fancyhead[R]{\thepage}%
  \fi
  \renewcommand{\headrule}{%
    \hrule\@height\qdissertation@headruleheight\@width\headwidth
    \vskip-\qdissertation@headruleheight
    \vbox to\z@{%
      \hbox to\headwidth{\hfill\vrule\@height\qdissertation@headruleheight@thick\@width3em}%
      \vss}%
  }%
  \renewcommand{\headrulewidth}{0pt}%
}

% Chapter opening (main matter / appendix): mark (left), page number + "CHAPTER N" / "APPENDIX A" (right) with thick rule.
%                       Same small caps + letterspacing as plain running heads.
\fancypagestyle{chapter}{%
  \fancyhf{}%
  \ifqdissertation@twoside
    \fancyhead[LE,RO]{\thepage}%
  \else
    \fancyhead[R]{\thepage}%
  \fi
  \renewcommand{\headrule}{%
    \hrule\@height\qdissertation@headruleheight\@width\headwidth
    \vskip-\qdissertation@headruleheight
    \vbox to\z@{%
      \normalfont
      \setbox\z@\hbox{\Large\textls[50]{\qdissertation@scshape\ifqdissertation@italic\else\bfseries\fi\ \MakeUppercase{\@chapapp}~\qdissertation@chapterlabel}}%
      \hbox to\headwidth{\hfill\vrule\@height\qdissertation@headruleheight@thick\@width\wd\z@}%
      \hbox to\headwidth{\hfill\Large\textls[50]{\qdissertation@scshape\ifqdissertation@italic\else\bfseries\fi \MakeUppercase{\@chapapp}~\qdissertation@chapterlabel}}%
      \vss}%
  }%
  \renewcommand{\headrulewidth}{0pt}%
}

% A page left blank so that a chapter starts on a right-hand page carries no
% running head or page number.
\renewcommand{\cleardoublepage}{%
  \clearpage
  \if@twoside\ifodd\c@page\else
    \hbox{}\thispagestyle{empty}\newpage
    \if@twocolumn\hbox{}\newpage\fi
  \fi\fi
}

\pagestyle{plain}

% ------------------------------------------------------------------------------
% Chapter and appendix headings
% ------------------------------------------------------------------------------
% Main matter: "1 Title", "2 Title". Appendix: "A Title", "B Title".
% Front matter chapters (unnumbered) get no number. \qdissertation@chapterlabel is
% what appears in the header (number or appendix letter).
\def\@makechapterhead#1{%
  \vspace*{\baselineskip}%
  {\noindent\Huge\raggedright\ifqdissertation@italic\itshape\else\bfseries\fi
    \if@mainmatter
      \thechapter\quad
    \else
      \ifqdissertation@inappendix
        \qdissertation@chapterletter\quad
      \fi
    \fi
    #1\par}%
  \vspace{\baselineskip}%
  \ifqdissertation@parindent \everypar{\noindent \everypar{}}\fi
}
\def\@makeschapterhead#1{%
  \vspace*{\baselineskip}%
  {\noindent\Huge\raggedright\ifqdissertation@italic\itshape\else\bfseries\fi #1\par}%
  \vspace{\baselineskip}%
  \ifqdissertation@parindent \everypar{\noindent \everypar{}}\fi
}

% First page of unstarred chapters: "chapter" style in main/appendix; "plainchapter" (thick bar, no text) in front matter.
% First page of starred chapters (Lists, Abstract, etc.): "plainchapter".
\newif\ifqdissertation@inappendix
\qdissertation@inappendixfalse
\newif\ifqdissertation@numberedchapter
\newcommand{\qdissertation@chapterletter}{}
\def\qdissertation@chapterlabel{\ifqdissertation@inappendix \qdissertation@chapterletter \else \thechapter \fi}

% After \backmatter, chapters are appendices: numbering A, B, C and section numbers A.1, A.2, ...
\newcounter{qdissertation@appendixtoc@flag}
\let\qdissertation@orig@backmatter\backmatter
\renewcommand{\backmatter}{%
  \qdissertation@orig@backmatter
  \global\qdissertation@inappendixtrue
  \setcounter{chapter}{0}%
  \setcounter{section}{0}%
  \gdef\@chapapp{\appendixname}%
  \gdef\thechapter{\@Alph\c@chapter}%
  % Distinct link targets: otherwise appendix A reuses chapter.1, section.1.1
  % and so on, and links to the appendix land in chapter 1.
  \gdef\theHchapter{appendix.\@Alph\c@chapter}%
  \gdef\thesection{\thechapter.\@arabic\c@section}%
  \gdef\thesubsection{\thesection.\@arabic\c@subsection}%
  \gdef\thesubsubsection{\thesubsection.\@arabic\c@subsubsection}%
  \gdef\theparagraph{\thesubsubsection.\@arabic\c@paragraph}%
  \gdef\thesubparagraph{\theparagraph.\@arabic\c@subparagraph}%
  \setcounter{secnumdepth}{3}%
  \setcounter{qdissertation@appendixtoc@flag}{0}%
}

\let\qdissertation@orig@appendix\appendix
\renewcommand{\appendix}{%
  \qdissertation@orig@appendix
  \global\qdissertation@inappendixtrue
}

% On each (unstarred) chapter: use "chapter" style on first page in main matter or
% appendix; otherwise "plain". Only numbered chapters (main + appendix) get label in mark.
\pretocmd{\@chapter}{%
  \if@mainmatter
    \qdissertation@numberedchaptertrue
    \thispagestyle{chapter}%
  \else
    \ifqdissertation@inappendix
      \qdissertation@numberedchaptertrue
      \refstepcounter{chapter}%
      \xdef\qdissertation@chapterletter{\@Alph\c@chapter}%
      \global\advance\c@qdissertation@appendixtoc@flag\@ne
      \thispagestyle{chapter}%
    \else
      \qdissertation@numberedchapterfalse
      \thispagestyle{plainchapter}%
    \fi
  \fi
  \pagestyle{plain}%
}{}{}

% Starred chapters (Lists, Dedication, Acknowledgements, Bibliography, License, etc.): set mark and use plainchapter style.
% Patch at begin document so we run after packages that may redefine \@schapter.
% Prepend thispagestyle so TOC/LOF/LOT/glossary (all use \chapter*) get plainchapter; append mark and pagestyle.
% (\apptocmd cannot append code that uses the argument #1; it failed
% silently, so the running head kept the previous chapter.) Hook code is
% stored as given, so the parameter is a single #.
\AtBeginDocument{%
  \let\qdissertation@orig@schapter\@schapter
  \def\@schapter#1{%
    \thispagestyle{plainchapter}%
    \qdissertation@orig@schapter{#1}%
    \qdissertation@numberedchapterfalse
    \chaptermark{#1}%
    \pagestyle{plain}%
  }%
}

% TOC/LOF/LOT use uppercase names (e.g. LIST OF FIGURES); set mark to title case so header small caps look correct.
% Table of contents: patch at class load (book's definition is usually not redefined).
\patchcmd{\tableofcontents}{\@starttoc{toc}}{\chaptermark{Contents}\thispagestyle{plainchapter}\@starttoc{toc}}{}{}
% Bibliography: set mark to title case (natbib uses \bibsection; plain book uses \thebibliography).
\AtBeginDocument{%
  \patchcmd{\bibsection}{\@mkboth{\MakeUppercase{\bibname}}{\MakeUppercase{\bibname}}}{\@mkboth{\bibname}{\bibname}}{}{}%
  \patchcmd{\thebibliography}{\@mkboth{\MakeUppercase\bibname}{\MakeUppercase\bibname}}{\@mkboth{\bibname}{\bibname}}{}{}%
}%
% LOF/LOT/LOA: run with \MakeUppercase disabled; ensure plainchapter on first page (patch before wrapping).
\AtBeginDocument{%
  \patchcmd{\listoffigures}{\chapter*{\listfigurename}}{\chapter*{\listfigurename}\thispagestyle{plainchapter}}{}{}%
  \patchcmd{\listoftables}{\chapter*{\listtablename}}{\chapter*{\listtablename}\thispagestyle{plainchapter}}{}{}%
  \let\qdissertation@orig@listoffigures\listoffigures
  \renewcommand{\listoffigures}{%
    \let\qdissertation@saved@MakeUppercase\MakeUppercase
    \let\MakeUppercase\@firstofone
    \qdissertation@orig@listoffigures
    \let\MakeUppercase\qdissertation@saved@MakeUppercase
  }%
  \let\qdissertation@orig@listoftables\listoftables
  \renewcommand{\listoftables}{%
    \let\qdissertation@saved@MakeUppercase\MakeUppercase
    \let\MakeUppercase\@firstofone
    \qdissertation@orig@listoftables
    \let\MakeUppercase\qdissertation@saved@MakeUppercase
  }%
  \@ifundefined{listofalgorithms}{}{%
    \let\qdissertation@orig@listofalgorithms\listofalgorithms
    \renewcommand{\listofalgorithms}{%
      \let\qdissertation@saved@MakeUppercase\MakeUppercase
      \let\MakeUppercase\@firstofone
      \qdissertation@orig@listofalgorithms
      \let\MakeUppercase\qdissertation@saved@MakeUppercase
    }%
  }%
}

% Standard book class omits \numberline for backmatter chapters, so appendix
% entries in the TOC would show no "A", "B". We wrap \addcontentsline and
% inject \numberline for appendix chapters so the TOC shows "A Title", "B Title".
\def\qdissertation@toc@name{toc}%
\def\qdissertation@level@chapter{chapter}%
\def\qdissertation@wrap@addcontentsline{%
  \let\qdissertation@orig@addcontentsline\addcontentsline
  \def\addcontentsline##1##2##3{%
    \edef\qdissertation@toc@arg{##1}%
    \edef\qdissertation@level@arg{##2}%
    \ifx\qdissertation@toc@arg\qdissertation@toc@name
      \ifx\qdissertation@level@arg\qdissertation@level@chapter
        \ifnum\c@qdissertation@appendixtoc@flag>\z@
          \global\advance\c@qdissertation@appendixtoc@flag\m@ne
          \qdissertation@orig@addcontentsline{##1}{##2}{\protect\numberline{\thechapter}##3}%
        \else
          \qdissertation@orig@addcontentsline{##1}{##2}{##3}%
        \fi
      \else
        \qdissertation@orig@addcontentsline{##1}{##2}{##3}%
      \fi
    \else
      \qdissertation@orig@addcontentsline{##1}{##2}{##3}%
    \fi
  }%
}
\AtBeginDocument{\qdissertation@wrap@addcontentsline}

% Put the bibliography into the TOC as a chapter
\patchcmd{\thebibliography}{\bibsection}{\bibsection\addcontentsline{toc}{chapter}{\bibname}}{}{}

% Supply \leftmark for running heads.
% Numbered chapters (main matter + appendix): label + title (e.g. "1. Introduction", "A. Title").
% Unnumbered (starred) chapters: title only (Contents, Abstract, Bibliography, License, etc.).
\renewcommand{\chaptermark}[1]{%
  \ifqdissertation@numberedchapter
    \markboth{\qdissertation@chapterlabel. #1}{}%
  \else
    \markboth{#1}{}%
  \fi
}
\renewcommand{\sectionmark}[1]{%
  \if@mainmatter
    \markboth{\ifnum\c@secnumdepth>\z@\thesection\ \fi#1}{}%
  \else
    \ifqdissertation@inappendix
      \markboth{\ifnum\c@secnumdepth>\z@\thesection\ \fi#1}{}%
    \fi
  \fi
}
\renewcommand{\subsectionmark}[1]{}

% ------------------------------------------------------------------------------
% Metadata and title page
% ------------------------------------------------------------------------------
% User commands store values in internal macros used by \maketitlepage and \bib

\newcommand{\qdissertation@title}{}
\newcommand{\qdissertation@author}{}
\newcommand{\qdissertation@degree}{}
\newcommand{\qdissertation@university}{Your University}
% The date format without a language package: "11 December 2026". With
% babel, \today (title pages included) follows the document language.
\newcommand{\qdissertation@today}{\number\day\ \ifcase\month\or
  January\or February\or March\or April\or May\or June\or
  July\or August\or September\or October\or November\or December\fi
  \ \number\year}
\newcommand{\qdissertation@date}{\today}
\let\today\qdissertation@today

\renewcommand{\title}[1]{\gdef\qdissertation@title{#1}}
\renewcommand{\author}[1]{\gdef\qdissertation@author{#1}}
\newcommand{\degree}[1]{\gdef\qdissertation@degree{#1}}
\newcommand{\university}[1]{\gdef\qdissertation@university{#1}}
\renewcommand{\date}[1]{\gdef\qdissertation@date{#1}}

% ------------------------------------------------------------------------------
% License and copyright (SPDX)
% ------------------------------------------------------------------------------
% \license{SPDX-ID} enables a copyright page after the abstract and a License
% chapter before the bibliography. Optional: \copyrightholder, \licenseyear.

\newif\ifqdissertation@license
\qdissertation@licensefalse
\gdef\qdissertation@licenseid{}%
\gdef\qdissertation@copyrightholder{}%
\gdef\qdissertation@licenseyear{}%

\newcommand{\license}[1]{%
  \qdissertation@licensetrue
  \gdef\qdissertation@licenseid{#1}%
}
\newcommand{\copyrightholder}[1]{\gdef\qdissertation@copyrightholder{#1}}
\newcommand{\licenseyear}[1]{\gdef\qdissertation@licenseyear{#1}}

% Map SPDX identifier to {display name, URL}. Unknown IDs get generic spdx.org link.
\def\qdissertation@setlicfrompair#1{\expandafter\qdissertation@setlicfrompair@aux#1}
\def\qdissertation@setlicfrompair@aux#1#2{\gdef\qdissertation@lic@name{#1}\gdef\qdissertation@lic@url{#2}}
\expandafter\def\csname qdissertation@lic@MIT\endcsname{{MIT License}{https://spdx.org/licenses/MIT.html}}
\expandafter\def\csname qdissertation@lic@Apache-2.0\endcsname{{Apache License 2.0}{https://www.apache.org/licenses/LICENSE-2.0}}
\expandafter\def\csname qdissertation@lic@GPL-3.0-only\endcsname{{GNU GPL License v3.0 only}{https://spdx.org/licenses/GPL-3.0-only.html}}
\expandafter\def\csname qdissertation@lic@GPL-3.0-or-later\endcsname{{GNU GPL License v3.0 or later}{https://spdx.org/licenses/GPL-3.0-or-later.html}}
\expandafter\def\csname qdissertation@lic@AGPL-3.0-only\endcsname{{GNU AGPL License v3.0 only}{https://spdx.org/licenses/AGPL-3.0-only.html}}
\expandafter\def\csname qdissertation@lic@AGPL-3.0-or-later\endcsname{{GNU AGPL License v3.0 or later}{https://spdx.org/licenses/AGPL-3.0-or-later.html}}
\expandafter\def\csname qdissertation@lic@GFDL-1.3\endcsname{{GNU Free Documentation License 1.3}{https://www.gnu.org/licenses/fdl-1.3.html}}
\expandafter\def\csname qdissertation@lic@CC-BY-4.0\endcsname{{Creative Commons Attribution License 4.0}{https://creativecommons.org/licenses/by/4.0/legalcode}}
\expandafter\def\csname qdissertation@lic@CC-BY-SA-4.0\endcsname{{Creative Commons Attribution-ShareAlike License 4.0}{https://creativecommons.org/licenses/by-sa/4.0/legalcode}}
\expandafter\def\csname qdissertation@lic@CC-BY-NC-4.0\endcsname{{Creative Commons Attribution-NonCommercial License 4.0}{https://creativecommons.org/licenses/by-nc/4.0/legalcode}}
\expandafter\def\csname qdissertation@lic@CC-BY-NC-SA-4.0\endcsname{{Creative Commons Attribution-NonCommercial-ShareAlike License 4.0}{https://creativecommons.org/licenses/by-nc-sa/4.0/legalcode}}
\expandafter\def\csname qdissertation@lic@CC-BY-NC-ND-4.0\endcsname{{Creative Commons Attribution-NonCommercial-NoDerivatives License 4.0}{https://creativecommons.org/licenses/by-nc-nd/4.0/legalcode}}
\expandafter\def\csname qdissertation@lic@CC-BY-ND-4.0\endcsname{{Creative Commons Attribution-NoDerivatives License 4.0}{https://creativecommons.org/licenses/by-nd/4.0/legalcode}}
\expandafter\def\csname qdissertation@lic@CC0-1.0\endcsname{{CC0 1.0 Universal}{https://creativecommons.org/publicdomain/zero/1.0/legalcode}}
\expandafter\def\csname qdissertation@lic@BSD-2-Clause\endcsname{{BSD 2-Clause ``Simplified'' License}{https://spdx.org/licenses/BSD-2-Clause.html}}
\expandafter\def\csname qdissertation@lic@BSD-3-Clause\endcsname{{BSD 3-Clause ``New'' or ``Revised'' License}{https://spdx.org/licenses/BSD-3-Clause.html}}
\expandafter\def\csname qdissertation@lic@LPPL-1.3c\endcsname{{LaTeX Project Public License 1.3c}{https://www.latex-project.org/lppl/lppl-1-3c.html}}

% Resolve current \qdissertation@licenseid to display name and URL (from table above or generic)
\newcommand{\qdissertation@resolvelicense}{%
  \edef\qdissertation@lic@curid{\qdissertation@licenseid}%
  \edef\qdissertation@lic@cstest{qdissertation@lic@\qdissertation@lic@curid}%
  \expandafter\@ifundefined\expandafter{\qdissertation@lic@cstest}{%
    \gdef\qdissertation@lic@name{SPDX: \qdissertation@licenseid}%
    \gdef\qdissertation@lic@url{https://spdx.org/licenses/\qdissertation@licenseid.html}%
  }{%
    \expandafter\qdissertation@setlicfrompair\csname qdissertation@lic@\qdissertation@lic@curid\endcsname
  }%
}

% Copyright page: shown after the abstract when \license{...} was set
\newcommand{\qdissertation@copyrightpage}{%
  \clearpage
  \thispagestyle{empty}%
  \qdissertation@resolvelicense
  \vfill
  \begin{center}
    \ \vfill
    Copyright\ \textcopyright\ \ifdefempty{\qdissertation@licenseyear}{\number\year}{\qdissertation@licenseyear}\ %
    \ifdefempty{\qdissertation@copyrightholder}{\qdissertation@author}{\qdissertation@copyrightholder}\par
    \vspace{1ex}
    % REUSE-IgnoreStart
    This work is licensed under the \qdissertation@lic@name.\\{\ttfamily SPDX-License-Identifier: \qdissertation@licenseid}\\
    % REUSE-IgnoreEnd
    Full text: \url{\qdissertation@lic@url}
  \end{center}
  \cleardoublepage
}

\newcommand{\maketitlepage}{%
  \begin{titlepage}
    \thispagestyle{empty}% No page number on title page
    \begin{center}
      \vspace*{3ex}
      {\Huge\bfseries \qdissertation@title\par}
      \vfill
      {\LARGE \qdissertation@author\par}
      \vfill\vfill\vfill
      % Only show the degree sentence if a non-empty degree has been set
      \ifdefempty{\qdissertation@degree}{}{%
        {\Large A dissertation submitted for the degree of\par}
        {\Large\bfseries \qdissertation@degree\par}%
        \vspace{4ex}%
      }%
      \vspace{8ex}
      {\Large \qdissertation@university\par}
      \vspace{2ex}
      {\Large \qdissertation@date\par}
    \end{center}
  \end{titlepage}%
  % One-sided, titlepage resets the page counter to 1 when it ends, so
  % the next page would be i again. Front matter counts on from the
  % title page (i); \mainmatter restarts at 1 in arabic.
  \setcounter{page}{2}%
}

% Dedication: \dedication{...} inserts an unnumbered dedication chapter at that point.
\newcommand{\dedication}[1]{%
  \chapter[Dedication]{}\chaptermark{Dedication}%
  \ \hfill\parbox{0.5\textwidth}{\begin{flushright}\slshape
  #1%
  \end{flushright}}\hspace{2.4em}%
}

% Full front-matter sequence: title page, optional copyright page, abstract,
% then \frontlists (TOC, List of Figures, List of Tables, List of Algorithms, List of Acronyms).
\renewcommand{\maketitle}[1]{%
  \maketitlepage
  \ifqdissertation@license
    \qdissertation@copyrightpage
  \else
    \cleardoublepage
  \fi
  \begingroup
    \chapter{Abstract}%
    #1%
  \endgroup
  \cleardoublepage
  \frontlists
}

% ------------------------------------------------------------------------------
% Front matter: TOC and optional lists of figures, tables, algorithms
% ------------------------------------------------------------------------------
% We scan .lof/.lot/.loa (populated when .aux was read via our \@writefile patch)
% and only output each list if it has at least one entry.

\newif\ifqdissertation@haslof
\newif\ifqdissertation@haslot
\newif\ifqdissertation@hasloa

% Standard \contentsline is 3-arg; hyperref uses 4. Consume 3 and optionally gobble 4th.
\newcommand{\qdissertation@checklof}{%
  \qdissertation@hasloffalse
  \begingroup
    \makeatletter
    \let\addvspace\@gobble
    \def\contentsline##1##2##3{%
      \global\qdissertation@hasloftrue
      \@ifnextchar\bgroup{\@gobble}{}%
    }%
    \IfFileExists{\jobname.lof}{\input{\jobname.lof}}{}%
  \endgroup
}
\newcommand{\qdissertation@checklot}{%
  \qdissertation@haslotfalse
  \begingroup
    \makeatletter
    \let\addvspace\@gobble
    \def\contentsline##1##2##3{%
      \global\qdissertation@haslottrue
      \@ifnextchar\bgroup{\@gobble}{}%
    }%
    \IfFileExists{\jobname.lot}{\input{\jobname.lot}}{}%
  \endgroup
}
\newcommand{\qdissertation@checkloa}{%
  \qdissertation@hasloafalse
  \begingroup
    \makeatletter
    \let\addvspace\@gobble
    \def\contentsline##1##2##3{%
      \global\qdissertation@hasloatrue
      \@ifnextchar\bgroup{\@gobble}{}%
    }%
    \IfFileExists{\jobname.loa}{\input{\jobname.loa}}{}%
  \endgroup
}

\newcommand{\frontlists}{%
  \tableofcontents
  \cleardoublepage
  \qdissertation@checklof
  \ifqdissertation@haslof
    % The contents entry comes before the list, so that it points at the
    % list's first page; \cleardoublepage puts the anchor on that page.
    \cleardoublepage\phantomsection
    \addcontentsline{toc}{chapter}{\listfigurename}%
    \listoffigures
    \cleardoublepage
  \fi
  \qdissertation@checklot
  \ifqdissertation@haslot
    % The contents entry comes before the list, so that it points at the
    % list's first page; \cleardoublepage puts the anchor on that page.
    \cleardoublepage\phantomsection
    \addcontentsline{toc}{chapter}{\listtablename}%
    \listoftables
    \cleardoublepage
  \fi
  \qdissertation@checkloa
  \ifqdissertation@hasloa
    % The contents entry comes before the list, so that it points at the
    % list's first page; \cleardoublepage puts the anchor on that page.
    \cleardoublepage\phantomsection
    \addcontentsline{toc}{chapter}{\@ifundefined{listalgorithmname}{List of Algorithms}{\listalgorithmname}}%
    \listofalgorithms
    \cleardoublepage
  \fi
  \ifqdissertation@hasacronyms
    % Only print if the acronym index file exists in the current directory.
    % This avoids accidentally picking up an unrelated \jobname.acr from TeX search paths.
    \IfFileExists{./\jobname.acr}{%
      \printglossary[type=\acronymtype]%
      \cleardoublepage
    }{%
      \PackageWarning{qdissertation}{Acronyms defined but ./\jobname.acr missing. Run makeglossaries (or make) to build the List of Acronyms. Skipping list.}%
    }%
  \fi
}

% ------------------------------------------------------------------------------
% Bibliography
% ------------------------------------------------------------------------------
% Title of the bibliography chapter (natbib uses \bibname in \bibsection).
\renewcommand{\bibname}{References}
% \bib{basename} sets bibliography style (harvard -> agsm, numeric -> plainnat),
% optionally prints the License chapter (with full text if qdissertation-licenses.tex
% defined it for this SPDX ID), then \bibliography{basename}.
% DOIs from the bibliography style (plainnat prints \doi{...}) link to
% doi.org; the .bbl only provides \doi when it is undefined.
\providecommand{\doi}[1]{\href{https://doi.org/#1}{doi:\,\nolinkurl{#1}}}
\newcommand{\bib}[1]{%
  \ifqdissertation@cite@harvard
    \bibliographystyle{plainnat}% author-year citations; same reference list (with DOIs) as numeric
  \else
    \bibliographystyle{plainnat}%
  \fi
  \ifqdissertation@license
    \qdissertation@resolvelicense
    \chapter*{License}\label{sec:license}%
    \qdissertation@numberedchapterfalse
    \chaptermark{License}%
    \addcontentsline{toc}{chapter}{License}%
    % REUSE-IgnoreStart
    This work is licensed under the \qdissertation@lic@name.\\{\ttfamily SPDX-License-Identifier: \qdissertation@licenseid}\par
    % REUSE-IgnoreEnd
    \vspace{1ex}
    \edef\qdissertation@lic@textcs{qdissertation@licensetext@\qdissertation@licenseid}%
    \expandafter\@ifundefined\expandafter{\qdissertation@lic@textcs}{%
      The full license text is available at: \url{\qdissertation@lic@url}\par
    }{%
      {\small\@nameuse{\qdissertation@lic@textcs}\par}%
    }%
    \vspace{2\baselineskip}%
  \fi
  \bibliography{#1}%
}

\makeatother
