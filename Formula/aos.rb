class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1019.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/aos-darwin-arm64"
    sha256 "41b2337a3e56529e53fe9a7978fa4c448f2b56fc4342da0dfd9368f0021ae907"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/aoscompose-darwin-arm64"
      sha256 "41b2337a3e56529e53fe9a7978fa4c448f2b56fc4342da0dfd9368f0021ae907"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/aosguard-darwin-arm64"
      sha256 "6a6ffff6ecf89480ced7d36b9f7db8dd72da8689387b14775177e2ff22e162f1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "9bfbe847450b9ead5a9dbd5b6f445a8b491daa6a95ca31241dce60e6419a07b8"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/aos-linux-amd64"
      sha256 "1d1e0dabf168874b99fe1dc77723f0f3a06507e8e352f3da2ee7df86aa95fcae"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/aoscompose-linux-amd64"
        sha256 "1d1e0dabf168874b99fe1dc77723f0f3a06507e8e352f3da2ee7df86aa95fcae"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/aosguard-linux-amd64"
        sha256 "c06ab0bcd7e55e6888526bac81c16cd549f6c6fb39c5d333cf11c9ed4ca575e0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/treehouse-linux-amd64"
        sha256 "a6ccbc29ab55a7032d8ddfee103c1947717bc193fca4b0c94a7d0f6a51bf7c53"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/aos-linux-arm64"
      sha256 "f3349abcb7422cd57780a68933ebd94e0de9e402341cc16a109938146b938815"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/aoscompose-linux-arm64"
        sha256 "f3349abcb7422cd57780a68933ebd94e0de9e402341cc16a109938146b938815"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/aosguard-linux-arm64"
        sha256 "aeb55f398c09857a97dc1a5a3ea12c3617b2978010ab2b7d32ca3ea7d09688e2"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1019.0/treehouse-linux-arm64"
        sha256 "486fcc3140f87b184b035e95fd5cbc1537352c947998728b7d13c2609c9b0532"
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
