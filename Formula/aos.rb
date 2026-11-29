class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.708.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/aos-darwin-arm64"
    sha256 "16ac148b2dd5be9c66175a4c9a177387bc7187fd67a0a0f16fb4762a1e794fb8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/aoscompose-darwin-arm64"
      sha256 "16ac148b2dd5be9c66175a4c9a177387bc7187fd67a0a0f16fb4762a1e794fb8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/aosguard-darwin-arm64"
      sha256 "cd8f8d3a11df6746b30c0474a2b182948b94a77e4171c6c6e9438ccd449cbe4a"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "83fc1403a8e6263470ce5ae2bd6d93707115c8d82acfbba64af14659cf15d105"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/aos-linux-amd64"
      sha256 "b3e4410ce5c66af7177df3c6301c9da71783ce7e56c66c6d8c82dcfa5c343d7a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/aoscompose-linux-amd64"
        sha256 "b3e4410ce5c66af7177df3c6301c9da71783ce7e56c66c6d8c82dcfa5c343d7a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/aosguard-linux-amd64"
        sha256 "9f67518b8e55946ba308daaa2bc1d1459ca0c5d4cd98b281612ea9a022194e74"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/treehouse-linux-amd64"
        sha256 "036586de52befa7c659f0a01b0b4caa5501591fee54a64dccb6db3712499de95"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/aos-linux-arm64"
      sha256 "9bd7ea9d7c4adc48f7f4b843ed29521189e097c4c2c6fe385807fae8c48f61e1"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/aoscompose-linux-arm64"
        sha256 "9bd7ea9d7c4adc48f7f4b843ed29521189e097c4c2c6fe385807fae8c48f61e1"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/aosguard-linux-arm64"
        sha256 "fb4b2df5639c2b4a2f751038ca66c12fb38e45a17ff65cee64caca9fd9533cca"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.708.0/treehouse-linux-arm64"
        sha256 "30b442a958316903185d6e758272fb4e93349ee86627ada650f0a1bfa093c6b8"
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
