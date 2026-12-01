class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.737.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/aos-darwin-arm64"
    sha256 "a8f12d038962bd5439d402bc5b6efdb8293eb9a33d337a6ba6a64a003bdd42f9"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/aoscompose-darwin-arm64"
      sha256 "a8f12d038962bd5439d402bc5b6efdb8293eb9a33d337a6ba6a64a003bdd42f9"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/aosguard-darwin-arm64"
      sha256 "35eaf746d906fb4de246abf2fca7fd85e160610e91613954eb32ea81edc43fd3"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0f2dc9c2d86700a220de47785e4a080579dd90b65627ac4a48847a38523b2494"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/aos-linux-amd64"
      sha256 "06fcb627a43e52fe16f76916ccd9bdf59d7f85da2b63e9dcd211492c15ceb32a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/aoscompose-linux-amd64"
        sha256 "06fcb627a43e52fe16f76916ccd9bdf59d7f85da2b63e9dcd211492c15ceb32a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/aosguard-linux-amd64"
        sha256 "3bbf0da22939ac70a4b21d71f80d5d7575bac1cc34edaa766985f87b21d777b1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/treehouse-linux-amd64"
        sha256 "2b5c96e83806aa11d3473b7f0d55ac70b491de31afe560adcdb79c971afde91d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/aos-linux-arm64"
      sha256 "aaee8f0b4fabd49f463dd30dd1e4c921f624e002274a32900dab461c05994832"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/aoscompose-linux-arm64"
        sha256 "aaee8f0b4fabd49f463dd30dd1e4c921f624e002274a32900dab461c05994832"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/aosguard-linux-arm64"
        sha256 "852fb2e517478816ff05b55affab18f2d3d191e3da58f8de9a76999dc403f242"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.737.0/treehouse-linux-arm64"
        sha256 "3d398c2d010d2d3de82f9bf4417391d902b4fcba0e837bee3a4175aef10337a1"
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
