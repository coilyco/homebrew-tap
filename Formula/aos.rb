class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.863.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/aos-darwin-arm64"
    sha256 "e061c86e8771c0ad9fde0710a7b13d2193a1a61d11f79e9da7d23eabab101ece"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/aoscompose-darwin-arm64"
      sha256 "e061c86e8771c0ad9fde0710a7b13d2193a1a61d11f79e9da7d23eabab101ece"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/aosguard-darwin-arm64"
      sha256 "2133870177eb2fbd132b7b795ae57e7fbb4d1448697f43cd4e7068aea21099a3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "259a78f7712443c087a30b4eb50146cbfafb53465e03de0bdd1aaa06c5095e8e"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/aos-linux-amd64"
      sha256 "c8e4a403126a7f48dea16b4b6b5ef2b4226340aee59698ee45983f57633e36da"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/aoscompose-linux-amd64"
        sha256 "c8e4a403126a7f48dea16b4b6b5ef2b4226340aee59698ee45983f57633e36da"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/aosguard-linux-amd64"
        sha256 "2d9ddf7ecc6b9366a4ccba238adeb1656f4ff58d73c8a87ef6ebbf79f525954b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/treehouse-linux-amd64"
        sha256 "5f97f62f1da3c30ea3776717ff2ad12042238369aa68cfe6958aaee5685d82e8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/aos-linux-arm64"
      sha256 "2c7092bd74d18bf81653f6b8df76d473624ec818262278d575e410ab52f923c9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/aoscompose-linux-arm64"
        sha256 "2c7092bd74d18bf81653f6b8df76d473624ec818262278d575e410ab52f923c9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/aosguard-linux-arm64"
        sha256 "86cb49367b3f726d64a5d8633b2592b626d0db5c61bf9f025aa01c465717b4da"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.863.0/treehouse-linux-arm64"
        sha256 "284c5e75cbe1f25eb9091eb51c5433d2e00b3be1d364cb1eefac34f40097cb67"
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
