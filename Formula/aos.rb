class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1217.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/aos-darwin-arm64"
    sha256 "90d7a62f7a9e05cceb18bfde59a5cff967202a35ebf23138c38ce08c83824d5b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/aoscompose-darwin-arm64"
      sha256 "90d7a62f7a9e05cceb18bfde59a5cff967202a35ebf23138c38ce08c83824d5b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/aosguard-darwin-arm64"
      sha256 "ff031b8101cf5c269714dfb3f5cd4af6f2d38de5d1f8673d4d149498ea53f6ab"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "b7e0fd07055d9a52a21064e5821a22d09f9b68ea8a3b77a48a85d6736ee77a04"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/aos-linux-amd64"
      sha256 "a50ca8e791fc5df0a0f119800d791cbc6638480b30d8297be621745d00d3779d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/aoscompose-linux-amd64"
        sha256 "a50ca8e791fc5df0a0f119800d791cbc6638480b30d8297be621745d00d3779d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/aosguard-linux-amd64"
        sha256 "0e68e0959cb7dda4c19d52efa774d516ff461e6ae06844d0945af00a8d8f28dd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/treehouse-linux-amd64"
        sha256 "944ea60b4304c17ec17e1d7e153656cd83abd16b9524d8830703f9f17f27462a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/aos-linux-arm64"
      sha256 "a4927f77c1c1ed8f6e5184d98c5c831cc51c4cfd1b1df08a4fb658c9ebcb3ef0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/aoscompose-linux-arm64"
        sha256 "a4927f77c1c1ed8f6e5184d98c5c831cc51c4cfd1b1df08a4fb658c9ebcb3ef0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/aosguard-linux-arm64"
        sha256 "b9ed615d4d31a0f190293954ad3dbcbd7f9121cb49a2fbfbd36fe6337497f51d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1217.0/treehouse-linux-arm64"
        sha256 "5bcab4e20d8b969c7725fc1c902f11878cf2ca5c65c243116b34a53448ae3358"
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
    # treectl is the command and treehouse its alias. The aterm link ended with the
    # alias window (COI-4022).
    bin.install_symlink bin/"treehouse" => "treectl"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
  end
end
