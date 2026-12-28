class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1129.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/aos-darwin-arm64"
    sha256 "bebca4065d32d59413ff6521cba8bf64fb3b40565d7dc170a558b5d91903acf2"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/aoscompose-darwin-arm64"
      sha256 "bebca4065d32d59413ff6521cba8bf64fb3b40565d7dc170a558b5d91903acf2"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/aosguard-darwin-arm64"
      sha256 "a75aa1ab091205740cf5ce2ce4c901f3095598de750ad7ff353051489f7a917d"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1085066dce1edb857857ffe64a04af77186257d9dd719c4796f90a04b96eb5f4"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/aos-linux-amd64"
      sha256 "45f774070077d4cf995e4e84b2dadca562c1e778922d21f2ab07e5575d3f52c1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/aoscompose-linux-amd64"
        sha256 "45f774070077d4cf995e4e84b2dadca562c1e778922d21f2ab07e5575d3f52c1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/aosguard-linux-amd64"
        sha256 "db282763a0a7b6bdfdbc117da978cbcff6c6cc63d8e701c90c67bd7ef224992e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/treehouse-linux-amd64"
        sha256 "e851191170f5b17f66c0a9773ab49d8b83a28dca650d14fbb8b7e26b05d8f68b"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/aos-linux-arm64"
      sha256 "fc9a07224bdd02bf0c9ed471353e0af021f79e6acf27f02ea21656307e5d2f90"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/aoscompose-linux-arm64"
        sha256 "fc9a07224bdd02bf0c9ed471353e0af021f79e6acf27f02ea21656307e5d2f90"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/aosguard-linux-arm64"
        sha256 "c159e10575dbbdd4c47309c9ffa5f363471928819bf2c96ce981eb4413f87e40"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1129.0/treehouse-linux-arm64"
        sha256 "d8634569628a148f79ed9ed8c378e6d8edcb552cc4fe77e2ecf2feb2d2f65838"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
