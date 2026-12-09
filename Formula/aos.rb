class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.795.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/aos-darwin-arm64"
    sha256 "85c3d8413bc3e008c0d45312d83a6a07473700fee9778fd827fcbc195a4394d8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/aoscompose-darwin-arm64"
      sha256 "85c3d8413bc3e008c0d45312d83a6a07473700fee9778fd827fcbc195a4394d8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/aosguard-darwin-arm64"
      sha256 "1da56a17376cd05fe9b4fc0fa9fdaff3360a3b262b6e2261f4fdde82bcb57baa"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0541ac27e36bbcef2c1ac37e75a730844a401f34c31f858b914eb179ec614afc"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/aos-linux-amd64"
      sha256 "e13c40175ef56cccbcc9b26701c43a4a57d9fc99f1f62f52dcebc1be1f5e46d3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/aoscompose-linux-amd64"
        sha256 "e13c40175ef56cccbcc9b26701c43a4a57d9fc99f1f62f52dcebc1be1f5e46d3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/aosguard-linux-amd64"
        sha256 "aa75534fb1c5168a092309d7618c8d06d3d3579d929ed1a6a0ac6ebb4f0afc03"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/treehouse-linux-amd64"
        sha256 "cbf181160cee908e55d007c35cd7756890d680dcd6826bca5e1eae12abe7cc40"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/aos-linux-arm64"
      sha256 "f87d100f2bee91423268b172889191408ee176c5dc222aad843e4e9de0dcc852"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/aoscompose-linux-arm64"
        sha256 "f87d100f2bee91423268b172889191408ee176c5dc222aad843e4e9de0dcc852"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/aosguard-linux-arm64"
        sha256 "79fee8c698266eaffd394e0c1fc4a6d22f3b695e725c3f35426510205cd7a7f9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.795.0/treehouse-linux-arm64"
        sha256 "ff2ca1c2f512b10fa41f75a3ae2640cb0ae4f1585c44af253fe2a536732dbba9"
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
