class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.870.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/aos-darwin-arm64"
    sha256 "babfbb55756c7cecdfd990527d302671af6981536f412d4138d5dfbd7fb1612f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/aoscompose-darwin-arm64"
      sha256 "babfbb55756c7cecdfd990527d302671af6981536f412d4138d5dfbd7fb1612f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/aosguard-darwin-arm64"
      sha256 "f207df4b7a46ace64e1edfdd39ed3b31e3408d58b85169bf867f7203ceca8b4a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "698228bbeff24b9b26c3ac667785ab1201f86d9abfd4db0edbcb998d47d4e01a"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/aos-linux-amd64"
      sha256 "13f4e4bd70d0019d9bf45658def7bf9c9cc0de222160d37bd7ee7cef13289acb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/aoscompose-linux-amd64"
        sha256 "13f4e4bd70d0019d9bf45658def7bf9c9cc0de222160d37bd7ee7cef13289acb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/aosguard-linux-amd64"
        sha256 "11be6b671112677c84e1a1f1fc157769cd1cc508c9b3c495a86909b9d33f2bfd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/treehouse-linux-amd64"
        sha256 "fc7375ef1d2a0c0af42f2a8c57f603e1ba19d9ec78abf262203f46468020546f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/aos-linux-arm64"
      sha256 "a43e87a488cae53dd18e51f4213ed04a49f9a080e6409d39dcdf167101538925"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/aoscompose-linux-arm64"
        sha256 "a43e87a488cae53dd18e51f4213ed04a49f9a080e6409d39dcdf167101538925"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/aosguard-linux-arm64"
        sha256 "97c679a6536bf6b148606d71e517d23e64e2574e657867273adcba5e78bd6e3b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.870.0/treehouse-linux-arm64"
        sha256 "c8ecb05f3a5542192cf048a16822df6d1befaa0ec8a49b4439a3dbf2535114d9"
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
