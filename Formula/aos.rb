class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.711.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/aos-darwin-arm64"
    sha256 "dfd0ba09be2de6a7eb3db63aef5eec731f9331f1d71d3c4aea98e1c0440d0086"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/aoscompose-darwin-arm64"
      sha256 "dfd0ba09be2de6a7eb3db63aef5eec731f9331f1d71d3c4aea98e1c0440d0086"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/aosguard-darwin-arm64"
      sha256 "bfe1c6a24d0de1545ff57ca53a552d10c404a50a27e187c3d13eb87e3dfa7713"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "27dd721287c7ffc67da6cd40dbbe89eb7a8e8d9cf794d9a634de5260d2b4a907"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/aos-linux-amd64"
      sha256 "a1371fe8e5831e90b1f2893924ed0c2eced6a88a91ceab3cb11ba06b873c8e9b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/aoscompose-linux-amd64"
        sha256 "a1371fe8e5831e90b1f2893924ed0c2eced6a88a91ceab3cb11ba06b873c8e9b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/aosguard-linux-amd64"
        sha256 "5c00f7853c1c66b5e8d223e2f063c5fd524af19488118738c4a2097a71967fff"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/treehouse-linux-amd64"
        sha256 "c49ed2f69945b596f573ec35c296d409c25d6b72007606cae8f9351f6e16cc0e"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/aos-linux-arm64"
      sha256 "7b06bff7bceaf3971b83e94f5024eae037305cbb8d8eccfe6ee138f0dae5b21a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/aoscompose-linux-arm64"
        sha256 "7b06bff7bceaf3971b83e94f5024eae037305cbb8d8eccfe6ee138f0dae5b21a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/aosguard-linux-arm64"
        sha256 "c6b6846fcb3623aba0bd640d5358d933186209bbd840ecd6962fb6a5da41264a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.711.0/treehouse-linux-arm64"
        sha256 "e1503bf4e5191ece456a8dfe867a1ba46e8c54b63d1919a52f6421e0b8b87712"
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
