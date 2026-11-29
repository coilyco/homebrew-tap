class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.713.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/aos-darwin-arm64"
    sha256 "999aa52c6a6c9d18cf37c8c21590df9be33faa42c3c15dea1fd616cf0fcf2bdd"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/aoscompose-darwin-arm64"
      sha256 "999aa52c6a6c9d18cf37c8c21590df9be33faa42c3c15dea1fd616cf0fcf2bdd"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/aosguard-darwin-arm64"
      sha256 "d29ddd90229718e59d32630b1dfa28ea6b4c1b1bf960d14c643644b588dee9ad"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "434a405e260c7ac7b2c01951352bf8c3a3808e3d31a6fadeeb86b98796c79eb8"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/aos-linux-amd64"
      sha256 "6c64f3b23cd3d7755360031cd0402529110840b3dcac736133e0e8e7ebad8db8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/aoscompose-linux-amd64"
        sha256 "6c64f3b23cd3d7755360031cd0402529110840b3dcac736133e0e8e7ebad8db8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/aosguard-linux-amd64"
        sha256 "24b9d3cb148a219111c904f605189a5825e905c9d0866a1aa86d94f160047175"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/treehouse-linux-amd64"
        sha256 "aa640c01c8355cab11d42ce89b7dda5b43813fa1edc542f7c2a8eecf517672ba"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/aos-linux-arm64"
      sha256 "e1a23c50f02c76bdab56d1787c48ef4739eb30677e7a6de500fef9fbc1000a14"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/aoscompose-linux-arm64"
        sha256 "e1a23c50f02c76bdab56d1787c48ef4739eb30677e7a6de500fef9fbc1000a14"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/aosguard-linux-arm64"
        sha256 "46c1b10db116046268de3c9b860d0e66519c256675fb85434e8df22f45ec5cc2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.713.0/treehouse-linux-arm64"
        sha256 "0c230771f67de1930e118e89cbe01ddf0cab5f327c3ab3432b4f73b7c623654c"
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
