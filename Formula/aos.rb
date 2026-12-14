class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.917.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/aos-darwin-arm64"
    sha256 "0a55af848903ac08f86cbc490adf7bad9bdd11a43cee7e799ec78bf26610e96a"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/aoscompose-darwin-arm64"
      sha256 "0a55af848903ac08f86cbc490adf7bad9bdd11a43cee7e799ec78bf26610e96a"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/aosguard-darwin-arm64"
      sha256 "bde43f6b37f53923136de8dc43e80044be96729a68ff7c5a6f5b8f846a7aaaca"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "c8f68f97eba789b8792159ed4c4f323ca4f5f7c93cd9a2ef0e829ecf9205476d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/aos-linux-amd64"
      sha256 "300cad37b8bae5d8c68d6d739639e95a45633c564c9741a0c6d0b1863996d695"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/aoscompose-linux-amd64"
        sha256 "300cad37b8bae5d8c68d6d739639e95a45633c564c9741a0c6d0b1863996d695"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/aosguard-linux-amd64"
        sha256 "f4f0e2f89467c86d00188d13f1fe384acb6efc64b8d81772d1d3515d47baa464"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/treehouse-linux-amd64"
        sha256 "70cce95b5ba7c27b85787eac00ff2351c565471655bf762f6784cd2ce2d0bcc8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/aos-linux-arm64"
      sha256 "23b1d93783a7439403706693c76f09fba4e166226518b325ed90253f9fec6007"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/aoscompose-linux-arm64"
        sha256 "23b1d93783a7439403706693c76f09fba4e166226518b325ed90253f9fec6007"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/aosguard-linux-arm64"
        sha256 "36b5c5aa5c7a014cd76c87e8bf6ed815f15b6e3c98f041fa70b8315817af292b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.917.0/treehouse-linux-arm64"
        sha256 "3bc60bea04bcaa4bbb25f85247c153a16d99f6618ca5a6c1647fc38c54f0cd45"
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
