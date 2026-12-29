class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1146.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/aos-darwin-arm64"
    sha256 "d2fb86af541a4d0a3c3e832e2556c90c7e36c7f995a22ebe96c945efbf184103"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/aoscompose-darwin-arm64"
      sha256 "d2fb86af541a4d0a3c3e832e2556c90c7e36c7f995a22ebe96c945efbf184103"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/aosguard-darwin-arm64"
      sha256 "322df67adc2ee3eae75ffd4d2153c4f66cf93924971818bf25358fef2208495f"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "60588aa90111ff104c21303f5b12017a5646058a38362d6106e1ea723f03662d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/aos-linux-amd64"
      sha256 "d69a9c6cc0e786c23c952a1a90d354cbefa7941f9e931353a4c94914f61b240d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/aoscompose-linux-amd64"
        sha256 "d69a9c6cc0e786c23c952a1a90d354cbefa7941f9e931353a4c94914f61b240d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/aosguard-linux-amd64"
        sha256 "e6033f009f4bd981769f7f33f91f670789dcb6e635c63a869d6432a988e1ca3f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/treehouse-linux-amd64"
        sha256 "252f10b83fd40efadad8aae27db53bbcab68ecb3cd7bcd020d8b3fed4edfc9ea"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/aos-linux-arm64"
      sha256 "96837237499ff00d6c5fab9acc1ce81962fd6cf84164c29a72a80c8b4d3ff310"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/aoscompose-linux-arm64"
        sha256 "96837237499ff00d6c5fab9acc1ce81962fd6cf84164c29a72a80c8b4d3ff310"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/aosguard-linux-arm64"
        sha256 "45dcb389a9e3224cc853675be364ddc8ff90452e0ff0824f93ae01fd4943aefd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1146.0/treehouse-linux-arm64"
        sha256 "1d1ad16bc1473e028b2a41dc9afb81446ecb90d6a745d72c40cb80b223e44847"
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
