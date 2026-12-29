class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1155.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/aos-darwin-arm64"
    sha256 "cd2a549f25434705589dc3a6384f0d29bda493d515f5ba1a83f78786b2f5a81d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/aoscompose-darwin-arm64"
      sha256 "cd2a549f25434705589dc3a6384f0d29bda493d515f5ba1a83f78786b2f5a81d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/aosguard-darwin-arm64"
      sha256 "4587098920cbc8af67d6fcb19ef266326f699b9260b899ca4fb1e9b46c392e96"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1e278ce1892d6bb34e56314a35893790a9b208f2aa9ffb01b45b4d9066a4689f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/aos-linux-amd64"
      sha256 "a95dd58c8f399ccb6d0c773903ae09964dd77e57edcab0eda5b65755390b57cd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/aoscompose-linux-amd64"
        sha256 "a95dd58c8f399ccb6d0c773903ae09964dd77e57edcab0eda5b65755390b57cd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/aosguard-linux-amd64"
        sha256 "6f7d80da02c28c3491172d837421c9d3c3b16f200718b51601b121b878bc2567"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/treehouse-linux-amd64"
        sha256 "d20680fe4986b2add8f3b71df57940325a74bef00b242e97da695c7dd5d3e82a"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/aos-linux-arm64"
      sha256 "28395c3fef257291ee36f7291caab96aee183711a7a1ff76626145dc314f99b2"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/aoscompose-linux-arm64"
        sha256 "28395c3fef257291ee36f7291caab96aee183711a7a1ff76626145dc314f99b2"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/aosguard-linux-arm64"
        sha256 "e46009d8ad72f53661bcac3ab69bb9c07f37c39e81502729f8bb188932f449ef"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1155.0/treehouse-linux-arm64"
        sha256 "f14a54d1661ba9459007519f548caef515d4c75022425988af9c77d29e537648"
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
