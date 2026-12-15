class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.961.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/aos-darwin-arm64"
    sha256 "789d9ec5e7bcbcad32ed5892743c95a9e3a8b4a3f3b8c365965f0f434c25832f"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/aoscompose-darwin-arm64"
      sha256 "789d9ec5e7bcbcad32ed5892743c95a9e3a8b4a3f3b8c365965f0f434c25832f"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/aosguard-darwin-arm64"
      sha256 "c5c51eb45148e19c3eb821102d12ecc102dcc26fbf39f2931d4e880a21c338f8"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8ed7e0fee2fecc48377e4a99c0d8855621800bce8d6281eef680f298c99ff053"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/aos-linux-amd64"
      sha256 "9e9e279041c034b1d214565e42396c191097348d979d5568a20999224ce57887"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/aoscompose-linux-amd64"
        sha256 "9e9e279041c034b1d214565e42396c191097348d979d5568a20999224ce57887"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/aosguard-linux-amd64"
        sha256 "a7b152434938c6fab0c8df948d5360714c88768ae81c3dc6079722aa264a5739"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/treehouse-linux-amd64"
        sha256 "997539159f343a92850ac2d43f1ace28c571ccbba839028973e67ec1c3b04511"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/aos-linux-arm64"
      sha256 "21f90f950099e8cfa9514f7aab20039a4758fea6e2311a3d64f1cc95f18fcffe"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/aoscompose-linux-arm64"
        sha256 "21f90f950099e8cfa9514f7aab20039a4758fea6e2311a3d64f1cc95f18fcffe"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/aosguard-linux-arm64"
        sha256 "979fdaa140eceac339be868e76eb2f657306a5cb547e9f17401221963bb2b992"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.961.0/treehouse-linux-arm64"
        sha256 "84d92d4b158ec5600349cc4c7c8ea30eb498afd5fc50f5fe1496c97f55a9a08c"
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
