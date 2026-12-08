class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.773.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/aos-darwin-arm64"
    sha256 "d5070b41d57b25dfc101a390eff11b3739174f4477afef32e145208e3b56b18e"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/aoscompose-darwin-arm64"
      sha256 "d5070b41d57b25dfc101a390eff11b3739174f4477afef32e145208e3b56b18e"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/aosguard-darwin-arm64"
      sha256 "1c3a595ae6bb0e65a4f9c9edac7b14512b6eeacac5bdcecc53b2324360cf65d5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "e335d4b0d0529d7c6a2e54456a18fca19a3e7468dad7ac1b4d188985ea4f3bf0"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/aos-linux-amd64"
      sha256 "097e56c478abadbcb74034b859154cb612d89704e78ebc7a96b265c7417d4b4a"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/aoscompose-linux-amd64"
        sha256 "097e56c478abadbcb74034b859154cb612d89704e78ebc7a96b265c7417d4b4a"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/aosguard-linux-amd64"
        sha256 "335251e1fa4481e0dbfb82fd749e260e487cf76fa46be50a8af1cb3a2b5b52e4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/treehouse-linux-amd64"
        sha256 "65b11484bb12c10d6614749d38dfff404157e8019aad6910f8f1bab78b46eddb"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/aos-linux-arm64"
      sha256 "4923d626b145daca8a339452ea7d18a54a42d869319db8f691549f0bcfd544e7"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/aoscompose-linux-arm64"
        sha256 "4923d626b145daca8a339452ea7d18a54a42d869319db8f691549f0bcfd544e7"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/aosguard-linux-arm64"
        sha256 "c2d2bfe927ef033ecf6f19d071e589ec238d0c172088cdabd83e3dcbab2c535d"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.773.0/treehouse-linux-arm64"
        sha256 "14371c0703d3304d646ed6a093e6e273097799654968625eae06e87ea632fdce"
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
