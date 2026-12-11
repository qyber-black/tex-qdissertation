% qproposal.cls -- Qyber project plan / proposal class (article-style)
%
% Engines: pdfLaTeX, XeLaTeX, LuaLaTeX.
% Layout: A4, 12pt, 3cm margins; single line spacing by default; raggedright (default)
%   or justified; section-based running heads (no chapters).
% Style and typography are chosen to match qdissertation as closely as possible,
% but this class is self-contained and based on the article class.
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
% User commands (set in preamble):
%   \title{Initial Plan: <Project Title>}
%   \author{<Author Name>}
%   \supervisor{<Supervisor Name>}       (optional)
%   \date{<Date>}                        (optional, defaults to \today)
%   \license{SPDX-ID}                    (optional; enables short License section in \bib)
%   \copyrightholder{}, \licenseyear{}   (optional; used in License text)
%
% In document:
%   \maketitle
%   \begin{abstract}...\end{abstract}    (optional)
%   \bib{basename}                       for bibliography and optional License section.
%

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{qproposal}[2026/12/11 Qyber project plan/proposal class]

\makeatletter

% ------------------------------------------------------------------------------
% Class options (mirroring qdissertation where meaningful)
% ------------------------------------------------------------------------------

% Alignment: raggedright (default) or justified
\newif\ifqproposal@justify
\qproposal@justifyfalse
\DeclareOption{raggedright}{\qproposal@justifyfalse}
\DeclareOption{justified}{\qproposal@justifytrue}

% Font family: sans (default), serif, hacker (monospace-style)
\newif\ifqproposal@font@sans
\newif\ifqproposal@font@serif
\newif\ifqproposal@font@hacker
\qproposal@font@sanstrue
\qproposal@font@seriffalse
\qproposal@font@hackerfalse
\DeclareOption{sans}{%
  \qproposal@font@sanstrue
  \qproposal@font@seriffalse
  \qproposal@font@hackerfalse
}
\DeclareOption{serif}{%
  \qproposal@font@sansfalse
  \qproposal@font@seriftrue
  \qproposal@font@hackerfalse
}
\DeclareOption{hacker}{%
  \qproposal@font@sansfalse
  \qproposal@font@seriffalse
  \qproposal@font@hackertrue
}

% Obfuscation (LuaLaTeX only; same behaviour as qdissertation, but local to this class)
\newif\ifqproposal@noobfuscate
\qproposal@noobfuscatetrue
\DeclareOption{noobfuscate}{\qproposal@noobfuscatetrue}
\DeclareOption{obfuscate}{\qproposal@noobfuscatefalse}

% Citation style: numeric (default) or harvard (author-year)
\newif\ifqproposal@cite@harvard
\qproposal@cite@harvardfalse
\DeclareOption{harvard}{\qproposal@cite@harvardtrue}
\DeclareOption{numeric}{\qproposal@cite@harvardfalse}

% Single- vs double-sided layout (passed to base article class)
\newif\ifqproposal@twoside
\qproposal@twosidefalse
\DeclareOption{twoside}{%
  \PassOptionsToClass{twoside}{article}%
  \qproposal@twosidetrue
}
\DeclareOption{oneside}{%
  \PassOptionsToClass{oneside}{article}%
  \qproposal@twosidefalse
}

% Line spacing: single (default), onehalfspacing, or linespread115 / linespread12
\newif\ifqproposal@onehalfspacing
\newif\ifqproposal@linespread
\qproposal@onehalfspacingfalse
\qproposal@linespreadfalse
\DeclareOption{single}{%
  \qproposal@onehalfspacingfalse
  \qproposal@linespreadfalse
}
\DeclareOption{onehalfspacing}{\qproposal@onehalfspacingtrue\qproposal@linespreadfalse}
\DeclareOption{linespread115}{\qproposal@onehalfspacingfalse\qproposal@linespreadtrue\def\qproposal@linespreadval{1.15}}
\DeclareOption{linespread12}{\qproposal@onehalfspacingfalse\qproposal@linespreadtrue\def\qproposal@linespreadval{1.2}}

% Paragraph style: parskip (default) or parindent
\newif\ifqproposal@parindent
\qproposal@parindentfalse
\DeclareOption{parskip}{\qproposal@parindentfalse}
\DeclareOption{parindent}{\qproposal@parindenttrue}

% fullwidth = enable fullwidth environment and fullwidthfigure/table
\newif\ifqproposal@fullwidth
\qproposal@fullwidthfalse
\DeclareOption{fullwidth}{\qproposal@fullwidthtrue}

% italic = section/subsection headings in italic (default is bold/roman)
\newif\ifqproposal@italic
\qproposal@italicfalse
\DeclareOption{italic}{\qproposal@italictrue}

% Any other options are passed to the base article class
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}

\ProcessOptions\relax
\LoadClass[12pt,a4paper]{article}

% ------------------------------------------------------------------------------
% Packages for layout and behaviour (mirroring qdissertation, locally)
% ------------------------------------------------------------------------------

\RequirePackage{iftex}
\ifPDFTeX
  % LY1 as well, for the one glyph T1 lacks that text uses: the ellipsis
  % (see \textellipsis below). T1, loaded last, stays the default.
  \RequirePackage[LY1,T1]{fontenc}%
  \RequirePackage[utf8]{inputenc}%
  \RequirePackage{lmodern}%
\fi

\RequirePackage{fix-cm}% Allow CM to scale to arbitrary sizes if used
% A4 with 2.5cm at the sides (at 12pt about 88 characters a line in sans
% and 83 in serif; 2cm would give 96, past comfortable reading) and 2cm at
% top and bottom: the running head sits in the top margin and the foot is
% empty. The head height is set with the page styles below; heightrounded
% makes the text height a whole number of lines.
\RequirePackage[a4paper,hmargin=2.5cm,top=2cm,bottom=2cm,headsep=24pt,heightrounded]{geometry}

% Float placement: relaxed so floats sit close to references
\renewcommand{\topfraction}{0.9}
\renewcommand{\bottomfraction}{0.7}
% At least a tenth of a page with top or bottom floats is text (LaTeX:
% 0.2): at 0.05 the text room, about two lines, could not hold a heading
% with the two lines kept with it, and the page overflowed.
\renewcommand{\textfraction}{0.1}
\renewcommand{\floatpagefraction}{0.8}
% A page of floats alone starts at the top, with the floats the usual
% \floatsep apart, instead of LaTeX's default of centring them vertically
% and spreading them over the page.
\setlength{\@fptop}{0pt}
\setlength{\@fpsep}{\floatsep}
\setlength{\@fpbot}{0pt plus 1fil}
\setlength{\@dblfptop}{0pt}
\setlength{\@dblfpsep}{\dblfloatsep}
\setlength{\@dblfpbot}{0pt plus 1fil}
\setcounter{topnumber}{4}
\setcounter{bottomnumber}{3}
\setcounter{totalnumber}{6}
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

\RequirePackage{graphicx}
% ragged2e before amsmath: ragged2e replaces \@arrayparboxrestore and warns
% that "Command \@arrayparboxrestore has changed" if amsmath has already
% extended it; loaded first, amsmath extends ragged2e's version instead.
\ifqproposal@justify
  % Table cells, parboxes and minipages ragged right even in justified
  % text: their narrow measure leaves justified lines very loose.
  \RequirePackage[raggedrightboxes]{ragged2e}% justified body; still available for local \RaggedRight
\else
  \RequirePackage[document]{ragged2e}% ragged-right paragraphs
\fi
\RequirePackage{amsmath,amsfonts,amssymb}
\RequirePackage[dvipsnames,svgnames]{xcolor}
\RequirePackage[tracking]{microtype}
\RequirePackage{setspace}
\RequirePackage{etoolbox}

% fullwidth content via adjustwidth if requested
\ifqproposal@fullwidth
  \IfFileExists{changepage.sty}{%
    \RequirePackage[strict]{changepage}%
  }{%
    \IfFileExists{chngpage.sty}{%
      \RequirePackage[strict]{chngpage}%
    }{%
      \PackageWarning{qproposal}{fullwidth option requires changepage or chngpage; fullwidth disabled}%
      \qproposal@fullwidthfalse
    }%
  }%
\fi

% LOF/LOT/LOA writefile patch (same idea as qdissertation, but local names)
\newwrite\tf@lof
\newwrite\tf@lot
\newwrite\tf@loa
\long\def\qproposal@writelist#1#2{%
  \@ifundefined{qproposal@opened@#1}{%
    \immediate\openout\csname tf@#1\endcsname\jobname.#1
    \expandafter\gdef\csname qproposal@opened@#1\endcsname{}%
  }{}%
  \immediate\write\csname tf@#1\endcsname{\unexpanded{#2}}%
}
\def\qproposal@write@lof#1{\qproposal@writelist{lof}{#1}}
\def\qproposal@write@lot#1{\qproposal@writelist{lot}{#1}}
\def\qproposal@write@loa#1{\qproposal@writelist{loa}{#1}}
\long\def\qproposal@writefile#1#2{%
  \edef\qproposal@write@arg{#1}%
  \ifx\qproposal@write@arg\qproposal@lofstr
    \qproposal@write@lof{#2}%
  \else
    \ifx\qproposal@write@arg\qproposal@lotstr
      \qproposal@write@lot{#2}%
    \else
      \ifx\qproposal@write@arg\qproposal@loastr
        \qproposal@write@loa{#2}%
      \else
        \@gobbletwo{#1}{#2}%
      \fi
    \fi
  \fi
}
\def\qproposal@lofstr{lof}\def\qproposal@lotstr{lot}\def\qproposal@loastr{loa}
\patchcmd{\document}{\let\@writefile\@gobbletwo}{\let\@writefile\qproposal@writefile}{}{}

% Citations: natbib with options matching class (harvard or numeric)
\ifqproposal@cite@harvard
  \RequirePackage[authoryear,round,sort&compress,longnamesfirst]{natbib}%
  \bibpunct{(}{)}{;}{a}{,}{,}%
\else
  \RequirePackage[numbers,sort&compress,square]{natbib}%
  \bibpunct{[}{]}{,}{n}{,}{,}%
\fi
% Between bibliography entries: natbib's default is the list item spacing,
% 10pt at 12pt, close to a blank line.
\setlength{\bibsep}{4pt plus 1pt minus 1pt}
\RequirePackage{xurl}
\RequirePackage{hyperref}
% breakurl is for DVI output only: with pdfTeX writing PDF, hyperref links
% already break across lines and breakurl only warns that it is not needed.
\ifPDFTeX
  \ifnum\pdfoutput<1
    \RequirePackage[hyphenbreaks]{breakurl}%
  \fi
\fi

% Glossaries: acronyms from acronyms.tex (\gls gives the long form on first use).
% The class prints no list of acronyms, so it does not call \makeglossaries:
% glossaries warns at the end of every document that sets up a glossary it
% never prints. For a list, add \makeglossaries to the preamble and
% \printglossary[type=\acronymtype] where it should appear.
\RequirePackage[acronym,nomain,toc]{glossaries}
\setacronymstyle{long-short}
\newif\ifqproposal@hasacronyms
\qproposal@hasacronymsfalse
\pretocmd{\newacronym}{\global\qproposal@hasacronymstrue}{}{}
\newcommand{\qproposalacronymfile}{acronyms.tex}
% Read at the end of the preamble, so that a document can still change
% \qproposalacronymfile with \renewcommand after \documentclass.
\AtEndPreamble{%
  \IfFileExists{\qproposalacronymfile}{\input{\qproposalacronymfile}}{}%
}

% Redirect bare \cite to \citep and emit a warning
\renewcommand{\cite}{%
  \PackageWarning{qproposal}{Use \string\citep\space or \string\citet\space instead of \string\cite}%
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
\ifqproposal@italic
  \captionsetup{labelfont=it,textfont=it}%
\fi
\RequirePackage{textcomp}

% Epigraph (copied from qdissertation/qtex for completeness)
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
\cs_new_protected:Npn \qproposal@fontspecfamily #1#2#3
  { \fontspec_set_family:Nnn #1 {#3} {#2} }
\ExplSyntaxOff

% \qproposal@withlig\setmainfont{name}{features} runs
% \setmainfont{name}[<TeX ligatures>,features], and
% \qproposal@withligfam\macro{name}{features} runs \qproposal@fontspecfamily likewise,
% with the features expanded first: they may hold \qproposal@serifrenderer.
\def\qproposal@withlig#1#2#3{%
  \edef\qproposal@tmp{\noexpand#1{\unexpanded{#2}}[\qproposal@lig,#3]}\qproposal@tmp}
\def\qproposal@withligfam#1#2#3{%
  \edef\qproposal@tmp{\noexpand\qproposal@fontspecfamily\noexpand#1{\unexpanded{#2}}{\qproposal@lig,#3}}%
  \qproposal@tmp}
% TeX ligatures with a straight " (see the font configuration below).
\def\qproposal@textligatures{%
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
    \def\qproposal@lig{Ligatures=TeXOff,RawFeature=+qtlig}%
    % HarfBuzz mode needs luaotfload with luaharfbuzz (TeX Live 2020 on).
    \ifnum\directlua{tex.sprint(luaotfload and luaotfload.harfbuzz and 1 or 0)}=1
      \def\qproposal@serifrenderer{,Renderer=HarfBuzz}%
    \else
      \def\qproposal@serifrenderer{}%
      \PackageInfo{qproposal}{luaotfload has no HarfBuzz: Source Serif in node
        mode, without some kerning pairs after opening quotes}%
    \fi
  \else
    \def\qproposal@serifrenderer{}%
    \def\qproposal@lig{Ligatures=TeX}%
    % The mapping is in use if it turns `` into one glyph.
    \IfFontExistsTF{SourceSerif4-Regular.otf}{%
      \font\qproposal@maptest="[SourceSerif4-Regular.otf]:mapping=qtex-text" at 10pt
      \font\qproposal@maptestx="[SourceSerif4-Regular.otf]" at 10pt
      \setbox\z@\hbox{\qproposal@maptest ``}%
      \setbox\tw@\hbox{\qproposal@maptestx ``}%
      \ifdim\wd\z@<\wd\tw@
        \def\qproposal@lig{Mapping=qtex-text}%
      \else
        \PackageInfo{qtex}{Mapping qtex-text not found, so XeTeX sets "
          as a closing quote}%
      \fi
    }{}%
  \fi
}

% ------------------------------------------------------------------------------
% Font configuration (sans/serif/hacker, with optional Lua obfuscation)
% ------------------------------------------------------------------------------

% Every engine uses the same fonts: the pdfTeX packages below choose the
% OpenType versions through fontspec under LuaTeX and XeTeX, and newtxmath
% or newtxsf sets the mathematics, so fontspec is loaded with no-math.
% (fontspec used to load system fonts by name, "Source Sans Pro" and
% "Source Serif Pro"; Adobe renamed them Source Sans 3 and Source Serif 4,
% so the names were not found and the text fell back to TeX Gyre Heros or
% Termes, with Latin Modern Math.) Only obfuscation, which needs its own font files and is
% LuaLaTeX-only, still sets fonts with fontspec and unicode-math.
\newif\ifqproposal@obfuscating
\qproposal@obfuscatingfalse
\ifluatex \ifqproposal@noobfuscate \else \qproposal@obfuscatingtrue \fi \fi
\ifqproposal@obfuscating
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
        tfmdata.qproposal_obfuscated = true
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
      end, "qproposal_obfuscate_full_embed")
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
              if tfm and tfm.qproposal_obfuscated and perm[n.char] then
                n.char = PUA + perm[n.char]
              end
            elseif (n.id == hlist_id or n.id == vlist_id) and n.head then
              obfuscate_glyphs(n.head)
            end
          end
          return head
        end
        luatexbase.add_to_callback("pre_linebreak_filter", obfuscate_glyphs, "qproposal_obfuscate")
        luatexbase.add_to_callback("pre_output_filter", obfuscate_glyphs, "qproposal_obfuscate")
      }%
    }%
  }{%
    \PackageError{qproposal}{%
      Obfuscation requires fonts/obfuscate-perm.lua.\MessageBreak
      Generate it with the build script (see README).%
    }{Then re-run LaTeX.}%
  }%
  \ifqproposal@font@sans
    \IfFileExists{fonts/sans-obfuscated.otf}{%
      \def\qproposal@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/sans-obfuscated-Bold.otf}{\g@addto@macro\qproposal@obf@opts{,BoldFont=sans-obfuscated-Bold}}{}%
      \IfFileExists{fonts/sans-obfuscated-Italic.otf}{\g@addto@macro\qproposal@obf@opts{,ItalicFont=sans-obfuscated-Italic}}{}%
      \IfFileExists{fonts/sans-obfuscated-BoldItalic.otf}{\g@addto@macro\qproposal@obf@opts{,BoldItalicFont=sans-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/sans-obfuscated-SmallCaps.otf}{\g@addto@macro\qproposal@obf@opts{,SmallCapsFont=sans-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/sans-obfuscated-Slanted.otf}{\g@addto@macro\qproposal@obf@opts{,SlantedFont=sans-obfuscated-Slanted}}{}%
      \setmainfont{sans-obfuscated}[\qproposal@obf@opts]%
      \setsansfont{sans-obfuscated}[\qproposal@obf@opts]%
      \setmonofont{sans-obfuscated}[\qproposal@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qproposal}{%
        Obfuscation requires fonts/sans-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{Then re-run LaTeX.}%
    }%
  \fi
  \ifqproposal@font@serif
    \IfFileExists{fonts/serif-obfuscated.otf}{%
      \def\qproposal@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/serif-obfuscated-Bold.otf}{\g@addto@macro\qproposal@obf@opts{,BoldFont=serif-obfuscated-Bold}}{}%
      \IfFileExists{fonts/serif-obfuscated-Italic.otf}{\g@addto@macro\qproposal@obf@opts{,ItalicFont=serif-obfuscated-Italic}}{}%
      \IfFileExists{fonts/serif-obfuscated-BoldItalic.otf}{\g@addto@macro\qproposal@obf@opts{,BoldItalicFont=serif-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/serif-obfuscated-SmallCaps.otf}{\g@addto@macro\qproposal@obf@opts{,SmallCapsFont=serif-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/serif-obfuscated-Slanted.otf}{\g@addto@macro\qproposal@obf@opts{,SlantedFont=serif-obfuscated-Slanted}}{}%
      \setmainfont{serif-obfuscated}[\qproposal@obf@opts]%
      \setsansfont{serif-obfuscated}[\qproposal@obf@opts]%
      \setmonofont{serif-obfuscated}[\qproposal@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qproposal}{%
        Obfuscation requires fonts/serif-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{Then re-run LaTeX.}%
    }%
  \fi
  \ifqproposal@font@hacker
    \IfFileExists{fonts/hacker-obfuscated.otf}{%
      \def\qproposal@obf@opts{Path=fonts/,Extension=.otf}%
      \IfFileExists{fonts/hacker-obfuscated-Bold.otf}{\g@addto@macro\qproposal@obf@opts{,BoldFont=hacker-obfuscated-Bold}}{}%
      \IfFileExists{fonts/hacker-obfuscated-Italic.otf}{\g@addto@macro\qproposal@obf@opts{,ItalicFont=hacker-obfuscated-Italic}}{}%
      \IfFileExists{fonts/hacker-obfuscated-BoldItalic.otf}{\g@addto@macro\qproposal@obf@opts{,BoldItalicFont=hacker-obfuscated-BoldItalic}}{}%
      \IfFileExists{fonts/hacker-obfuscated-SmallCaps.otf}{\g@addto@macro\qproposal@obf@opts{,SmallCapsFont=hacker-obfuscated-SmallCaps}}{}%
      \IfFileExists{fonts/hacker-obfuscated-Slanted.otf}{\g@addto@macro\qproposal@obf@opts{,SlantedFont=hacker-obfuscated-Slanted}}{}%
      \setmainfont{hacker-obfuscated}[\qproposal@obf@opts]%
      \setsansfont{hacker-obfuscated}[\qproposal@obf@opts]%
      \setmonofont{hacker-obfuscated}[\qproposal@obf@opts]%
      \renewcommand{\labelitemi}{\normalfont\char"B7}%
      \renewcommand{\labelitemii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiii}{\normalfont\char"B7}%
      \renewcommand{\labelitemiv}{\normalfont\char"B7}%
    }{%
      \PackageError{qproposal}{%
        Obfuscation requires fonts/hacker-obfuscated.otf.\MessageBreak
        Generate it with the build script (see README).%
      }{Then re-run LaTeX.}%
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
  \ifqproposal@noobfuscate \else
    \PackageWarningNoLine{qproposal}{Obfuscation is LuaLaTeX-only; using normal fonts}%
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
    \def\qproposal@zifour#1#2{%
      \InputIfFileExists{#2zi4.fd}{}{}%
      \@ifundefined{#1+zi4}{}{%
        \DeclareFontShape{#1}{zi4}{m}{it}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{m}{sl}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{it}{<->ssub*zi4/b/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{sl}{<->ssub*zi4/b/n}{}%
        \DeclareFontShape{#1}{zi4}{m}{sc}{<->ssub*zi4/m/n}{}%
        \DeclareFontShape{#1}{zi4}{b}{sc}{<->ssub*zi4/b/n}{}}}%
    \qproposal@zifour{T1}{t1}\qproposal@zifour{OT1}{ot1}\qproposal@zifour{LY1}{ly1}%
  \else
    \qproposal@textligatures
    \defaultfontfeatures{}%
    \IfFontExistsTF{SourceSerif4-Regular.otf}{%
      \qproposal@withlig\setmainfont{SourceSerif4}{Extension=.otf,
        UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
        BoldItalicFont=*-BoldIt,Numbers={Proportional,Lining}\qproposal@serifrenderer}%
    }{}%
    \IfFontExistsTF{SourceSans3-Regular.otf}{%
      \qproposal@withlig\setsansfont{SourceSans3}{Extension=.otf,
        UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
        BoldItalicFont=*-BoldIt,Numbers={Proportional,Lining}}%
    }{}%
    \qproposal@withlig\setmonofont{Inconsolatazi4}{Extension=.otf,
      UprightFont=*-Regular,BoldFont=*-Bold,ItalicFont=*-Regular,
      BoldItalicFont=*-Bold,SlantedFont=*-Regular,BoldSlantedFont=*-Bold,
      SmallCapsFont=*-Regular,WordSpace=1}%
    % A document's own fontspec families keep fontspec's usual default.
    \defaultfontfeatures{Ligatures=TeX}%
  \fi
  \ifqproposal@font@sans \renewcommand{\familydefault}{\sfdefault}\fi
  \ifqproposal@font@serif \renewcommand{\familydefault}{\rmdefault}\fi
  \ifqproposal@font@hacker \renewcommand{\familydefault}{\ttdefault}\fi
  % Figures: proportional in running text, tabular (every digit one width)
  % where digits must align: tables, lists of contents and formulas. The
  % tabular families are the Type1 TLF versions under pdfTeX and fontspec
  % families of the same files with Numbers=Tabular otherwise.
  \edef\qproposal@prop@rm{\rmdefault}%
  \edef\qproposal@prop@sf{\sfdefault}%
  \let\qproposal@tab@rm\qproposal@prop@rm
  \let\qproposal@tab@sf\qproposal@prop@sf
  \ifPDFTeX
    \IfFileExists{T1SourceSerifFour-TLF.fd}{\def\qproposal@tab@rm{SourceSerifFour-TLF}}{}%
    \IfFileExists{T1SourceSansThree-TLF.fd}{\def\qproposal@tab@sf{SourceSansThree-TLF}}{}%
  \else
    \qproposal@withligfam\qproposal@tab@rm{SourceSerif4}{Extension=.otf,
      UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
      BoldItalicFont=*-BoldIt,Numbers={Lining,Tabular}\qproposal@serifrenderer}%
    \qproposal@withligfam\qproposal@tab@sf{SourceSans3}{Extension=.otf,
      UprightFont=*-Regular,ItalicFont=*-RegularIt,BoldFont=*-Bold,
      BoldItalicFont=*-BoldIt,Numbers={Lining,Tabular}}%
  \fi
  % Mathematics: newtxmath with its serif italic letters under serif, and
  % newtxsf with sans italic letters and Greek under sans and hacker.
  \ifqproposal@font@serif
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
    {\def\qproposal@math@sf{SourceSansThree-TLF}}%
    {\def\qproposal@math@sf{SourceSansPro-TLF}}%
  \IfFileExists{OT1SourceSerifFour-TLF.fd}%
    {\def\qproposal@math@rm{SourceSerifFour-TLF}}%
    {\def\qproposal@math@rm{SourceSerifPro-LF}}%
  \def\qproposal@math@tt{zi4}%
  \ifqproposal@font@sans \let\qproposal@math@body\qproposal@math@sf \let\qproposal@math@it\qproposal@math@sf \fi
  \ifqproposal@font@serif \let\qproposal@math@body\qproposal@math@rm \let\qproposal@math@it\qproposal@math@rm \fi
  % Inconsolata has no italic: \mathit under hacker is Source Sans italic.
  \ifqproposal@font@hacker \let\qproposal@math@body\qproposal@math@tt \let\qproposal@math@it\qproposal@math@sf \fi
  \DeclareSymbolFont{operators}{OT1}{\qproposal@math@body}{m}{n}%
  \SetSymbolFont{operators}{bold}{OT1}{\qproposal@math@body}{b}{n}%
  \DeclareSymbolFontAlphabet{\mathrm}{operators}%
  \DeclareMathAlphabet{\mathbf}{OT1}{\qproposal@math@body}{b}{n}%
  \DeclareMathAlphabet{\mathit}{OT1}{\qproposal@math@it}{m}{it}%
  \SetMathAlphabet{\mathit}{bold}{OT1}{\qproposal@math@it}{b}{it}%
  \DeclareMathAlphabet{\mathsf}{OT1}{\qproposal@math@sf}{m}{n}%
  \SetMathAlphabet{\mathsf}{bold}{OT1}{\qproposal@math@sf}{b}{n}%
  \DeclareMathAlphabet{\mathtt}{OT1}{\qproposal@math@tt}{m}{n}%
  \SetMathAlphabet{\mathtt}{bold}{OT1}{\qproposal@math@tt}{b}{n}%
  % newtxmath defines \openbox (its end-of-proof square); amsthm defines the
  % same name with \newcommand and stops with "Command \openbox already
  % defined" in any document that loads it. Release the name for amsthm.
  \@ifundefined{openbox}{}{\let\openbox\relax}%
\fi

% Tabular figures: the roman and sans families become their tabular
% versions, and the current font follows if it is one of them (typewriter
% is tabular already). Local to the group it is used in.
\@ifundefined{qproposal@tab@sf}{\let\qproposal@tabularfigures\relax}{%
  \def\qproposal@tabularfigures{%
    \let\rmdefault\qproposal@tab@rm
    \let\sfdefault\qproposal@tab@sf
    \edef\qproposal@curfam{\f@family}%
    \ifx\qproposal@curfam\qproposal@prop@rm \fontfamily{\qproposal@tab@rm}\selectfont\fi
    \ifx\qproposal@curfam\qproposal@prop@sf \fontfamily{\qproposal@tab@sf}\selectfont\fi
  }%
}
\AtBeginEnvironment{tabular}{\qproposal@tabularfigures}
\AtBeginEnvironment{tabular*}{\qproposal@tabularfigures}
\AtBeginEnvironment{tabularx}{\qproposal@tabularfigures}
\AtBeginEnvironment{longtable}{\qproposal@tabularfigures}
\AtBeginEnvironment{tblr}{\qproposal@tabularfigures}
\AtBeginEnvironment{longtblr}{\qproposal@tabularfigures}
\AtBeginEnvironment{talltblr}{\qproposal@tabularfigures}
% (After \makeatletter: parskip later patches \@starttoc at "\begingroup \makeatletter".)
\patchcmd{\@starttoc}{\makeatletter}{\makeatletter\qproposal@tabularfigures}{}{}

% Small caps and emphasis under the hacker option: Inconsolata (zi4) has no
% small caps and no italic or slanted shape, so \scshape and \itshape fall
% back to upright with a font warning, and \emph is invisible. The class's
% own small caps use \qproposal@scshape, which is upright under hacker; emphasis
% is bold there.
\ifqproposal@font@hacker
  \let\qproposal@scshape\upshape
  \IfFormatAtLeastTF{2020/10/01}{\DeclareEmphSequence{\bfseries}}{}%
\else
  \let\qproposal@scshape\scshape
\fi

% Typewriter hyphenation. The typewriter fonts are declared with \hyphenchar
% -1, so a long \texttt word cannot break and runs into the margin. The
% selectfont hook enables hyphenation for whichever typewriter font is
% selected, at any size (kernel 2021-06 or later). Not under the hacker
% option, whose body font is typewriter.
\ifqproposal@font@hacker\else
  \def\qproposal@tthyphen{%
    \edef\qproposal@curfamily{\f@family}%
    \edef\qproposal@ttfamily{\ttdefault}%
    \ifx\qproposal@curfamily\qproposal@ttfamily
      \hyphenchar\font=\defaulthyphenchar
    \fi
  }
  \IfFormatAtLeastTF{2021/06/01}{\AddToHook{selectfont}{\qproposal@tthyphen}}{}%
\fi

% Under the hacker option the body font is typewriter, and with \hyphenchar
% -1 a line cannot break even at an explicit hyphen: a compound such as
% Attribution-NonCommercial-ShareAlike ran into the margin. The hyphen
% character is set for the typewriter fonts as above, so explicit hyphens
% break, and \hyphenpenalty 10000 still keeps words from being hyphenated.
\ifqproposal@font@hacker
  \def\qproposal@tthyphen{%
    \edef\qproposal@curfamily{\f@family}%
    \edef\qproposal@ttfamily{\ttdefault}%
    \ifx\qproposal@curfamily\qproposal@ttfamily
      \hyphenchar\font=\defaulthyphenchar
    \fi
  }
  \IfFormatAtLeastTF{2021/06/01}{\AddToHook{selectfont}{\qproposal@tthyphen}}{}%
  \hyphenpenalty=10000
\fi

% ------------------------------------------------------------------------------
% Layout defaults (spacing, paragraph style, quotes, fullwidth)
% ------------------------------------------------------------------------------

\ifqproposal@onehalfspacing
  \onehalfspacing
\else
  \ifqproposal@linespread
    \linespread{\qproposal@linespreadval}%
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
\ifqproposal@justify\else \RaggedRight\fi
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

% Tight list style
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
\ifqproposal@parindent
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

% fullwidth environments when option fullwidth is set
\newlength{\qproposal@fullwidth@overhang}
\setlength{\qproposal@fullwidth@overhang}{2cm}% 5mm from the paper edge
\ifqproposal@fullwidth
  \newenvironment{fullwidth}{%
    \begin{adjustwidth}{-\qproposal@fullwidth@overhang}{-\qproposal@fullwidth@overhang}%
  }{%
    \end{adjustwidth}%
  }
  \newenvironment{fullwidthfigure}[1][htbp]{%
    \begin{figure}[#1]%
    \begin{adjustwidth}{-\qproposal@fullwidth@overhang}{-\qproposal@fullwidth@overhang}%
    \centering
  }{%
    \end{adjustwidth}%
    \end{figure}%
  }
  \newenvironment{fullwidthtable}[1][htbp]{%
    \begin{table}[#1]%
    \begin{adjustwidth}{-\qproposal@fullwidth@overhang}{-\qproposal@fullwidth@overhang}%
    \centering
  }{%
    \end{adjustwidth}%
    \end{table}%
  }
\else
  % Without the option -- or when changepage is unavailable, which disables
  % it above -- these must still exist, or a document that uses them stops
  % with "Environment fullwidthfigure undefined" rather than simply losing
  % the overhang. Degrade to ordinary floats.
  \newenvironment{fullwidth}{%
    \begingroup
  }{%
    \endgroup
  }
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

% newthought (drop-word style) matching qdissertation/qtex
\newskip\qproposal@newthoughtskip
\setlength{\qproposal@newthoughtskip}{1.0\baselineskip plus 0.5ex minus 0.2ex}
% The letterspaced phrase of \newthought sits in a box whose width is the
% same on every engine: its unspaced width plus 0.05em between characters.
% microtype letterspaces differently under pdfTeX, LuaTeX and XeTeX (up to
% 0.6pt a word), which changed how the rest of the paragraph broke.
\ExplSyntaxOn
\cs_new_protected:Npn \qproposal@lsbox #1
  {
    \hbox_set:Nn \l_tmpa_box { \qproposal@scshape #1 }
    \dim_set:Nn \l_tmpa_dim
      { \box_wd:N \l_tmpa_box + 0.05em * ( \str_count:n {#1} - 1 ) }
    \makebox [ \l_tmpa_dim ] [ l ] { \textls[50]{ \qproposal@scshape #1 } }
  }
\ExplSyntaxOff
\@ifundefined{textls}{%
  \newcommand{\newthought}[1]{\par\vspace{\qproposal@newthoughtskip}\noindent\textsc{#1}}%
}{%
  \newcommand{\newthought}[1]{\par\vspace{\qproposal@newthoughtskip}\noindent\qproposal@lsbox{#1}}%
}

% Display math spacing
% Compact display spacing. \normalsize resets the display skips, and it runs
% at \begin{document} and after every size change, so they are added to its
% internal definition (\normalsize<space>, the robust command's body).
\expandafter\g@addto@macro\csname normalsize\space\endcsname{%
  \abovedisplayskip 6\p@ \@plus2\p@ \@minus4\p@
  \belowdisplayskip 6\p@ \@plus2\p@ \@minus4\p@
}%
\normalsize

% Footnote rule
% Its height must net to zero (as LaTeX's does): the output routine does not
% budget for it, and extra height made pages with footnotes overfull.
\renewcommand{\footnoterule}{%
  \kern-3\p@
  \hrule width 0.4\columnwidth height 0.4pt
  \kern 2.6\p@
}

% ------------------------------------------------------------------------------
% Section/subsection formatting (titlesec)
% ------------------------------------------------------------------------------

\RequirePackage{titlesec}%
\ifqproposal@italic
  \titleformat{\section}[hang]{\normalfont\Large\itshape\raggedright}{\thesection}{1em}{}%
  \titleformat{\subsection}[hang]{\normalfont\large\itshape\raggedright}{\thesubsection}{1em}{}%
\else
  \titleformat{\section}[hang]{\normalfont\Large\bfseries\raggedright}{\thesection}{1em}{}%
  \titleformat{\subsection}[hang]{\normalfont\large\bfseries\raggedright}{\thesubsection}{1em}{}%
\fi
\titlespacing*{\section}{0pt}{3.5ex plus 1ex minus .2ex}{2.3ex plus .2ex}%
\titlespacing*{\subsection}{0pt}{3.25ex plus 1ex minus .2ex}{1.5ex plus .2ex}%

% First paragraph after section: no indent when parindent is enabled
% With parindent, LaTeX already leaves the first paragraph after a heading
% unindented. (A patch adding \noindent to \@afterheading started an empty
% paragraph after every heading: extra space before a following heading or
% list, and a lost \nobreak.)

% ------------------------------------------------------------------------------
% Page style (section-based running heads; no chapter bar)
% ------------------------------------------------------------------------------

\RequirePackage{fancyhdr}
\newlength{\qproposal@headruleheight}
\setlength{\qproposal@headruleheight}{0.4pt}
\geometry{headheight=14.5pt}% through geometry, keeping the margins

\fancypagestyle{plain}{%
  \fancyhf{}%
  \ifqproposal@twoside
    \fancyhead[LE,RO]{\thepage}%
    \fancyhead[LO,RE]{\textls[50]{\qproposal@scshape\leftmark}}%
  \else
    \fancyhead[L]{\textls[50]{\qproposal@scshape\leftmark}}%
    \fancyhead[R]{\thepage}%
  \fi
  \renewcommand{\headrulewidth}{\qproposal@headruleheight}%
}
\fancypagestyle{empty}{%
  \fancyhf{}%
  \renewcommand{\headrulewidth}{0pt}%
  \renewcommand{\footrulewidth}{0pt}%
}

\pagestyle{plain}
\renewcommand{\sectionmark}[1]{%
  \markboth{\ifnum\c@secnumdepth>\z@\thesection\ \fi#1}{}%
}
\renewcommand{\subsectionmark}[1]{%
  \markright{\ifnum\c@secnumdepth>\m@ne\thesubsection\ \fi#1}%
}

% Ensure LOF/LOT/LOA are closed after .aux is read so lists work if used
\AtBeginDocument{%
  \@ifundefined{qproposal@opened@lof}{}{\immediate\closeout\tf@lof}%
  \@ifundefined{qproposal@opened@lot}{}{\immediate\closeout\tf@lot}%
  \@ifundefined{qproposal@opened@loa}{}{\immediate\closeout\tf@loa}%
  % Release the streams: at \end{document} LaTeX writes list entries to any
  % defined \tf@lof etc., and a closed one goes to the terminal and log.
  \global\let\tf@lof\relax
  \global\let\tf@lot\relax
  \global\let\tf@loa\relax
}

% ------------------------------------------------------------------------------
% Metadata and license (minimal, self-contained)
% ------------------------------------------------------------------------------

\newcommand{\qproposal@title}{}
\newcommand{\qproposal@author}{}
\newcommand{\qproposal@supervisor}{}
% The date format without a language package: "11 December 2026". With
% babel, \today (title pages included) follows the document language.
\newcommand{\qproposal@today}{\number\day\ \ifcase\month\or
  January\or February\or March\or April\or May\or June\or
  July\or August\or September\or October\or November\or December\fi
  \ \number\year}
\newcommand{\qproposal@date}{\today}
\let\today\qproposal@today

\renewcommand{\title}[1]{\gdef\qproposal@title{#1}}
\renewcommand{\author}[1]{\gdef\qproposal@author{#1}}
\newcommand{\supervisor}[1]{\gdef\qproposal@supervisor{#1}}
\renewcommand{\date}[1]{\gdef\qproposal@date{#1}}

% Keywords (for abstract)
\gdef\qproposal@keywords{}%
\newif\ifqproposal@haskeywords
\qproposal@haskeywordsfalse
\newcommand{\keywords}[1]{%
  \gdef\qproposal@keywords{#1}%
  \ifstrempty{#1}{}{%
    \qproposal@haskeywordstrue
  }%
}

% License metadata (SPDX)
\newif\ifqproposal@license
\qproposal@licensefalse
\gdef\qproposal@licenseid{}%
\gdef\qproposal@copyrightholder{}%
\gdef\qproposal@licenseyear{}%
\newcommand{\license}[1]{%
  \qproposal@licensetrue
  \gdef\qproposal@licenseid{#1}%
}
\newcommand{\copyrightholder}[1]{\gdef\qproposal@copyrightholder{#1}}
\newcommand{\licenseyear}[1]{\gdef\qproposal@licenseyear{#1}}

% SPDX ID -> {display name, URL}
\def\qproposal@setlicfrompair#1{\expandafter\qproposal@setlicfrompair@aux#1}
\def\qproposal@setlicfrompair@aux#1#2{\gdef\qproposal@lic@name{#1}\gdef\qproposal@lic@url{#2}}
\expandafter\def\csname qproposal@lic@MIT\endcsname{{MIT License}{https://spdx.org/licenses/MIT.html}}
\expandafter\def\csname qproposal@lic@Apache-2.0\endcsname{{Apache License 2.0}{https://www.apache.org/licenses/LICENSE-2.0}}
\expandafter\def\csname qproposal@lic@GPL-3.0-only\endcsname{{GNU GPL License v3.0 only}{https://spdx.org/licenses/GPL-3.0-only.html}}
\expandafter\def\csname qproposal@lic@GPL-3.0-or-later\endcsname{{GNU GPL License v3.0 or later}{https://spdx.org/licenses/GPL-3.0-or-later.html}}
\expandafter\def\csname qproposal@lic@AGPL-3.0-only\endcsname{{GNU AGPL License v3.0 only}{https://spdx.org/licenses/AGPL-3.0-only.html}}
\expandafter\def\csname qproposal@lic@AGPL-3.0-or-later\endcsname{{GNU AGPL License v3.0 or later}{https://spdx.org/licenses/AGPL-3.0-or-later.html}}
\expandafter\def\csname qproposal@lic@GFDL-1.3\endcsname{{GNU Free Documentation License 1.3}{https://www.gnu.org/licenses/fdl-1.3.html}}
\expandafter\def\csname qproposal@lic@CC-BY-4.0\endcsname{{Creative Commons Attribution License 4.0}{https://creativecommons.org/licenses/by/4.0/legalcode}}
\expandafter\def\csname qproposal@lic@CC-BY-SA-4.0\endcsname{{Creative Commons Attribution-ShareAlike License 4.0}{https://creativecommons.org/licenses/by-sa/4.0/legalcode}}
\expandafter\def\csname qproposal@lic@CC-BY-NC-4.0\endcsname{{Creative Commons Attribution-NonCommercial License 4.0}{https://creativecommons.org/licenses/by-nc/4.0/legalcode}}
\expandafter\def\csname qproposal@lic@CC-BY-NC-SA-4.0\endcsname{{Creative Commons Attribution-NonCommercial-ShareAlike License 4.0}{https://creativecommons.org/licenses/by-nc-sa/4.0/legalcode}}
\expandafter\def\csname qproposal@lic@CC-BY-NC-ND-4.0\endcsname{{Creative Commons Attribution-NonCommercial-NoDerivatives License 4.0}{https://creativecommons.org/licenses/by-nc-nd/4.0/legalcode}}
\expandafter\def\csname qproposal@lic@CC-BY-ND-4.0\endcsname{{Creative Commons Attribution-NoDerivatives License 4.0}{https://creativecommons.org/licenses/by-nd/4.0/legalcode}}
\expandafter\def\csname qproposal@lic@CC0-1.0\endcsname{{CC0 1.0 Universal}{https://creativecommons.org/publicdomain/zero/1.0/legalcode}}
\expandafter\def\csname qproposal@lic@BSD-2-Clause\endcsname{{BSD 2-Clause ``Simplified'' License}{https://spdx.org/licenses/BSD-2-Clause.html}}
\expandafter\def\csname qproposal@lic@BSD-3-Clause\endcsname{{BSD 3-Clause ``New'' or ``Revised'' License}{https://spdx.org/licenses/BSD-3-Clause.html}}
\expandafter\def\csname qproposal@lic@LPPL-1.3c\endcsname{{LaTeX Project Public License 1.3c}{https://www.latex-project.org/lppl/lppl-1-3c.html}}

\newcommand{\qproposal@resolvelicense}{%
  \edef\qproposal@lic@curid{\qproposal@licenseid}%
  \edef\qproposal@lic@cstest{qproposal@lic@\qproposal@lic@curid}%
  \expandafter\@ifundefined\expandafter{\qproposal@lic@cstest}{%
    \gdef\qproposal@lic@name{SPDX: \qproposal@licenseid}%
    \gdef\qproposal@lic@url{https://spdx.org/licenses/\qproposal@licenseid.html}%
  }{%
    \expandafter\qproposal@setlicfrompair\csname qproposal@lic@\qproposal@lic@curid\endcsname
  }%
}

% Ensure footnotes/captions stay at least 11pt (\small)
\AtBeginDocument{%
  % \small, used for footnotes, captions and the bibliography, is 10.95pt at
  % 12pt: under the 11 point (11bp, 11.04pt) a word processor means, which
  % thesis rules such as Cardiff's set as the minimum. Make it 11bp.
  \def\qproposal@smallsize{11.04}%
  \expandafter\patchcmd\csname small\space\endcsname{\@xipt}{\qproposal@smallsize}{}%
    {\ClassWarningNoLine{qproposal}{Could not set \string\small\space to 11bp}}%
  \renewcommand{\footnotesize}{\small}%
}

% microtype and hyperref tuning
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
\ifqproposal@obfuscating \microtypesetup{protrusion=false}\fi
\ifqproposal@justify
  \ifXeTeX\else \microtypesetup{expansion=true}\fi
\else
  \microtypesetup{expansion=false}%
  \hbadness=9999
\fi

\hypersetup{%
  unicode=true,%
  breaklinks=true,%
  colorlinks=true,%
  linkcolor=DarkBlue,%
  citecolor=DarkGreen,%
  urlcolor=DarkBlue,%
  filecolor=DarkBlue,%
  menucolor=DarkBlue%
}
% \href text in DarkBlue (urlcolor); \url text in DarkGreen through \UrlFont.
% \href is not redefined: a redefinition reads the URL as an ordinary
% argument, and # or % in it then fails.
\def\UrlFont{\ttfamily\color{DarkGreen}}%

% ------------------------------------------------------------------------------
% Abstract environment (article-style, with rules and optional keywords)
% ------------------------------------------------------------------------------

\renewenvironment{abstract}{%
  \par\vspace*{-\parskip}\vspace*{-\baselineskip}\noindent%
  \small
  \quotation
  \noindent\rule{\linewidth}{0.4pt}\par\vspace{0.1ex}\noindent%
}{%
  \ifqproposal@haskeywords
    \par\vspace{0.25ex}\noindent\textbf{Keywords:}\ \qproposal@keywords%
  \fi
  \par\vspace*{-\baselineskip}\vspace{1ex}%
  \noindent\rule{\linewidth}{0.4pt}%
  \endquotation
}

% ------------------------------------------------------------------------------
% Maketitle (article-style, with optional Supervisor line)
% ------------------------------------------------------------------------------

\renewcommand{\maketitle}{%
  \par
  \begingroup
    \if@twocolumn
      \ifnum \col@number=\@ne
        \@maketitle
      \else
        \twocolumn[\@maketitle]%
      \fi
    \else
      \global\@topnum\z@
      \@maketitle
    \fi
    \thispagestyle{empty}%
  \endgroup
  \setcounter{footnote}{0}%
  \let\thanks\relax
  \let\maketitle\relax
  \let\@maketitle\relax
}

\def\@maketitle{%
  \begin{center}%
    {\LARGE\bfseries \qproposal@title\par}%
    \vspace{0.5ex}%
    {\large
      \lineskip .5em
      \qproposal@author\par
    }%
    \ifdefempty{\qproposal@supervisor}{}{%
      \vspace{0.5ex}%
      {\normalsize Supervisor: \qproposal@supervisor\par}%
    }%
    \vspace{0.5ex}%
    {\normalsize \qproposal@date\par}%
    \vspace{0.5ex}%
  \end{center}%
}

% ------------------------------------------------------------------------------
% Bibliography helper: \bib{basename}
% ------------------------------------------------------------------------------

\renewcommand{\bibname}{References}

% DOIs from the bibliography style (plainnat prints \doi{...}) link to
% doi.org; the .bbl only provides \doi when it is undefined.
\providecommand{\doi}[1]{\href{https://doi.org/#1}{doi:\,\nolinkurl{#1}}}
\newcommand{\bib}[1]{%
  \ifqproposal@cite@harvard
    \bibliographystyle{plainnat}% author-year citations; same reference list (with DOIs) as numeric
  \else
    \bibliographystyle{plainnat}%
  \fi
  \ifqproposal@license
    \qproposal@resolvelicense
    \section*{License}\label{sec:license}{\small%
    Copyright\ \textcopyright\ \ifdefempty{\qproposal@licenseyear}{\number\year}{\qproposal@licenseyear}\ %
    \ifdefempty{\qproposal@copyrightholder}{\qproposal@author}{\qproposal@copyrightholder}.\\
    % REUSE-IgnoreStart
    This work is licensed under the \qproposal@lic@name.\\{\ttfamily SPDX-License-Identifier: \qproposal@licenseid}\\
    % REUSE-IgnoreEnd
    Full text: \url{\qproposal@lic@url}}\par
  \fi
  \bibliography{#1}%
}

\makeatother

