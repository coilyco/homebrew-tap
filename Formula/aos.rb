class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1095.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1095.0/aos-darwin-arm64"
    sha256 "c48ae2adebb7022ca4b56dadaea70fdf75aeea94bd470f9218edeb79a389f756"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1095.0/aoscompose-darwin-arm64"
      sha256 "c48ae2adebb7022ca4b56dadaea70fdf75aeea94bd470f9218edeb79a389f756"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1095.0/aosguard-darwin-arm64"
      sha256 "8768177b0e8ff0a9aca7d20396757f16dd7444b997a80cc95db0b6952f3356e1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1095.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "aaf26387c44bd326f890a513255eb90bfbbc51fc80049f991d9f688e26302847"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1095.0/aos-linux-amd64"
      sha256 "5f7f60116c4934c7cfa09cd2c2af5f5dea5e45c989254c15678bbe073dd49feb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1095.0/aoscompose-linux-amd64"
        sha256 "5f7f60116c4934c7cfa09cd2c2af5f5dea5e45c989254c15678bbe073dd49feb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1095.0/aosguard-linux-amd64"
        sha256 "36d63affaea164f8a2915587215b7662792be609a39a25d203987085c2115b83"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1095.0/treehouse-linux-amd64"
        sha256 "5fd63b8083a2a194865924fb139a30a873e353771ec51f5ef3886c97401d5ea8"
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
