class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1021.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/aos-darwin-arm64"
    sha256 "28f3d3108bb011df2e8cd8ac015778f62649ab66b6ba37b3146a7c84f1b041ec"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/aoscompose-darwin-arm64"
      sha256 "28f3d3108bb011df2e8cd8ac015778f62649ab66b6ba37b3146a7c84f1b041ec"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/aosguard-darwin-arm64"
      sha256 "2b0d54bd93edbb0e36af4620b17028bd827a0384ecab015d1cf71b6925ecaf6e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fa70db11075781a466bc82ddb48189a5d68d25b53a9932b7669626b3df348072"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/aos-linux-amd64"
      sha256 "5caac9a2babe2542309d29ae610c3db7d47f350008e6594e9d2290f28b506e57"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/aoscompose-linux-amd64"
        sha256 "5caac9a2babe2542309d29ae610c3db7d47f350008e6594e9d2290f28b506e57"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/aosguard-linux-amd64"
        sha256 "abb76d8454362c7faab90c34c94ecd96f1e511567e8f73624e486f191d8d88ca"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/treehouse-linux-amd64"
        sha256 "9f6f3428363253739c0967ca3c5ea20e98de891ffd7abf54b0376dfd81a84201"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/aos-linux-arm64"
      sha256 "31f096fdcf08f6bb6c3a0344ebbfaf22ee2b6a7892835a288032c7e1bf6c2f7f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/aoscompose-linux-arm64"
        sha256 "31f096fdcf08f6bb6c3a0344ebbfaf22ee2b6a7892835a288032c7e1bf6c2f7f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/aosguard-linux-arm64"
        sha256 "e1141be230f115f1b34e8df02a007123939cbc9c108fbbb40ca34c298ed8a84f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1021.0/treehouse-linux-arm64"
        sha256 "9146327a1d9565de43cb38871af6f8326a7965fc40cb48e9cf3d81dddb2f0aa2"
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
