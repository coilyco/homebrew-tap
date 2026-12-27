class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1104.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/aos-darwin-arm64"
    sha256 "c81024cbcec0705c53c8340c8c0de11feefd12a710688cdd7239aea93e1be6f3"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/aoscompose-darwin-arm64"
      sha256 "c81024cbcec0705c53c8340c8c0de11feefd12a710688cdd7239aea93e1be6f3"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/aosguard-darwin-arm64"
      sha256 "3733144112d41139c65f3f358fdda625cf89696f478b7157e711a6255aa80893"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "71d0a4c9f1be7855c5e5b44fff5f413ca1c53fcb63dd396c3e443a26374baf3b"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/aos-linux-amd64"
      sha256 "25b8b22027e2fa9a2a92ed8a637f3a54058b11e6ebd71bdf6c3c35684bef8787"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/aoscompose-linux-amd64"
        sha256 "25b8b22027e2fa9a2a92ed8a637f3a54058b11e6ebd71bdf6c3c35684bef8787"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/aosguard-linux-amd64"
        sha256 "6251b9f71f3597d44d015ce9387f773e6388e9d1c355d4c6f8183c1d2cbdcce5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/treehouse-linux-amd64"
        sha256 "643b76be753c2b02e4ea5d95db496d301b75ae0bd361a2f3c7066f50454c4df8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/aos-linux-arm64"
      sha256 "d948c23fbc5bbae497ead6a061196f37873cfad1c3bbc19522807b4b34920ea6"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/aoscompose-linux-arm64"
        sha256 "d948c23fbc5bbae497ead6a061196f37873cfad1c3bbc19522807b4b34920ea6"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/aosguard-linux-arm64"
        sha256 "ca89b4371fa53fab273e351320fcee5ba3e12fe6988ddb40c3bc1560108df0c2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1104.0/treehouse-linux-arm64"
        sha256 "71cbfbd5f06987df60efc5ab647f05ed6381f885a2695cf060ddfa6f74afdb4c"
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
