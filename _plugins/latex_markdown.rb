# Lets you write LaTeX in Markdown the way you would in a paper:
#
#   inline      $x^2$             (and \( ... \))
#   displayed   $$ ... $$         (and \[ ... \])
#   numbered    \begin{equation} ... \end{equation}, align, gather, multline, …
#
# Markdown would otherwise read `|`, `*` and `_` inside formulas as tables,
# emphasis, etc. Before the page is converted, this plugin
#   - turns $...$ into kramdown's protected $$...$$ inline maths, and
#   - passes \begin{env} ... \end{env} blocks through untouched.
# Code blocks and `inline code` are left alone. Write \$ for a literal dollar.
#
# Applies to posts and drafts, and to any page with `math: true`;
# a post can opt out with `math: false`.

module FolioLatex
  ENVS = %w[equation align gather multline alignat flalign eqnarray split].freeze
  ENV_RE = /^[ \t]*(\\begin\{(#{ENVS.join("|")})\*?\}.*?\\end\{\2\*?\})[ \t]*$/m
  FENCE_RE = /^(```|~~~)[^\n]*\n.*?^\1[ \t]*$/m
  # $$...$$ (left as is), `code` (left as is), or a single-dollar formula
  INLINE_RE = /(\$\$.+?\$\$)|(`+)(.+?)\2|(?<![\\$])\$(?=[^\s$])((?:\\.|[^$\n]|\n(?!\s*\n))+?)(?<![\s\\])\$(?!\$)/m

  module_function

  def escape_html(s)
    s.gsub("&", "&amp;").gsub("<", "&lt;").gsub(">", "&gt;")
  end

  # A "|" inside a formula would start a Markdown table; \vert and \Vert
  # render identically in MathJax.
  def unpipe(math)
    math.gsub("\\|", "\\Vert ").gsub(/(?<!\\)\|/, "\\vert ")
  end

  def convert_text(text)
    text = text.gsub(ENV_RE) do
      "\n\n<div class=\"math-block\">\n#{escape_html(Regexp.last_match(1))}\n</div>\n\n"
    end
    text.gsub(INLINE_RE) do
      m = Regexp.last_match
      if m[2]
        m[0]
      elsif m[1]
        m[1].include?("\n") ? m[1] : unpipe(m[1])
      else
        "$$#{unpipe(m[4])}$$"
      end
    end
  end

  def convert(content)
    out = +""
    last = 0
    content.to_enum(:scan, FENCE_RE).each do
      m = Regexp.last_match
      out << convert_text(content[last...m.begin(0)])
      out << m[0]
      last = m.end(0)
    end
    out << convert_text(content[last..] || "")
    out
  end

  def applies?(doc)
    return false if doc.data["math"] == false
    ext = doc.respond_to?(:extname) ? doc.extname : File.extname(doc.path.to_s)
    return false unless %w[.md .markdown].include?(ext.to_s.downcase)
    coll = doc.respond_to?(:collection) && doc.collection ? doc.collection.label : nil
    %w[posts drafts].include?(coll) || doc.data["math"] == true
  end
end

Jekyll::Hooks.register [:documents, :pages], :pre_render do |doc|
  doc.content = FolioLatex.convert(doc.content) if FolioLatex.applies?(doc)
end
