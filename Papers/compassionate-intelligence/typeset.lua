-- Inline vector figures so the exported TeX is standalone.
function Image(el)
  local name = el.src:match('([^/]+)%.svg$') or el.src:match('([^/]+)%.pdf$')
  if name == 'physical-care-loop' or name == 'binary-information-value' then
    local file = assert(io.open('figures/' .. name .. '.tikz.tex', 'r'))
    local figure = file:read('*all')
    file:close()
    -- Pandoc's Figure block supplies the float and caption around this image.
    return pandoc.RawInline('latex', '\\resizebox{\\linewidth}{!}{%\n' ..
      figure .. '\n}\n')
  end
end

-- Long declaration names and paths must wrap rather than enter the margin.
function Code(el)
  if #el.text > 24 and el.text:match('^[%w_./:%-]+$') then
    return pandoc.RawInline('latex', '\\nolinkurl{' .. el.text .. '}')
  end
end

-- Keep named-result openings with enough of the statement to be intelligible.
function Header(el)
  return {pandoc.RawBlock('latex', '\\Needspace{9\\baselineskip}'), el}
end

function Para(el)
  if el.content[1] and el.content[1].t == 'Strong' then
    local opening = pandoc.utils.stringify(el.content[1])
    if opening:match('^Theorem ') or opening:match('^Proposition ')
       or opening:match('^Lemma ') or opening:match('^Corollary ')
       or opening:match('^Counterexample ') or opening:match('^Normative premise') then
      return {pandoc.RawBlock('latex', '\\Needspace{6\\baselineskip}'), el}
    end
  end
end

-- The short reproducibility commands should not split between pages.
function CodeBlock(el)
  return {pandoc.RawBlock('latex', '\\begin{samepage}'), el,
          pandoc.RawBlock('latex', '\\end{samepage}')}
end
