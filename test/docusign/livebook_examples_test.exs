defmodule DocuSign.LivebookExamplesTest do
  use ExUnit.Case, async: true

  @notebooks Path.wildcard(Path.join(__DIR__, "../../examples/*.livemd"))
  @elixir_block ~r/^(`{3,})elixir\n(.*?)^\1$/ms

  test "finds the notebooks" do
    assert @notebooks != []
  end

  for path <- @notebooks do
    name = Path.basename(path)
    @path path

    test "#{name} contains only well-formed Elixir blocks" do
      source = File.read!(@path)
      blocks = Regex.scan(@elixir_block, source, capture: :all_but_first)

      assert blocks != []

      for [_fence, code] <- blocks do
        assert {:ok, _ast} = Code.string_to_quoted(code)
      end

      refute Regex.replace(@elixir_block, source, "") =~ "```", "unbalanced code fence"
    end

    test "#{name} installs a docusign requirement that matches the current version" do
      version = Mix.Project.config()[:version]

      assert [_, requirement] = Regex.run(~r/^\s*\{:docusign, "([^"]+)"\}/m, File.read!(@path))
      assert Version.match?(version, requirement), "#{requirement} does not match #{version}"
    end
  end
end
