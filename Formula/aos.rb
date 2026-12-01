class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.744.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/aos-darwin-arm64"
    sha256 "2ce37ca0824faa69bb613814285876cd4d81d74f1b59a1411ca2dc9f3c8ac2d7"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/aoscompose-darwin-arm64"
      sha256 "2ce37ca0824faa69bb613814285876cd4d81d74f1b59a1411ca2dc9f3c8ac2d7"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/aosguard-darwin-arm64"
      sha256 "3948bb5c0fda9bace1fb362a8c39364ab93949209faa93dc1beb8d18463c03e4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "bc45e77ea3816421bc098a897d8d6f9a1f151b1b38854ede87fc7f93a7282e42"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/aos-linux-amd64"
      sha256 "faf130384f61c92a69108e6511de515614afaea6c3a758c3bd8629cea8a7b465"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/aoscompose-linux-amd64"
        sha256 "faf130384f61c92a69108e6511de515614afaea6c3a758c3bd8629cea8a7b465"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/aosguard-linux-amd64"
        sha256 "29895f78c49a79d3f179228c1175a7b25e5b060469accede259b1b47eb6d9698"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/treehouse-linux-amd64"
        sha256 "f9771316a10682d003f53c90f9a92a00a623bbcbfe91ab005ca76b42d0f9b3b5"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/aos-linux-arm64"
      sha256 "a371029b34e780b955e398c4ede90cf055db85c3abc737f096d9042100a5d5fe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/aoscompose-linux-arm64"
        sha256 "a371029b34e780b955e398c4ede90cf055db85c3abc737f096d9042100a5d5fe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/aosguard-linux-arm64"
        sha256 "1e3798e8840698035b99d549b6d966635142d903d6f0e9cc365517770cd977fa"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.744.0/treehouse-linux-arm64"
        sha256 "75d89b2f652f0807c69e947964fd8961d776d955c3bf5c043011bf13e2fa373f"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/treehouse to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("treehouse").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/treehouse"
    else
      resource("treehouse").stage { bin.install Dir["treehouse-*"].first => "treehouse" }
    end
    # aterm is the old name, kept for one release window (COI-3950).
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
