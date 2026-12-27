class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1067.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/aos-darwin-arm64"
    sha256 "fd0c877d806d13785a83fd14b1d5439475623da7daac0da7c73fe641b8d6c9ea"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/aoscompose-darwin-arm64"
      sha256 "fd0c877d806d13785a83fd14b1d5439475623da7daac0da7c73fe641b8d6c9ea"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/aosguard-darwin-arm64"
      sha256 "cfa37aa10903b29a199e321a0fa3e0b17939d3b1b6183b1d03e960490cee48d9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "8326f990e0e876264e3f47db4cc9f318aeefd45f68224b97c4a9ea78f56a99f1"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/aos-linux-amd64"
      sha256 "f074375972709de60f6934545f6d5d96299597298dd8af5df81e0a63d4470e62"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/aoscompose-linux-amd64"
        sha256 "f074375972709de60f6934545f6d5d96299597298dd8af5df81e0a63d4470e62"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/aosguard-linux-amd64"
        sha256 "00730cbaeae84fe7ebf15247131bc117f0706e8f246f4022833b870bbb6c527e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/treehouse-linux-amd64"
        sha256 "7b76db231b69b425ed519b5ec1d16d80cfd037eda76a74487fedcd966014c703"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/aos-linux-arm64"
      sha256 "5492c83d5a2a40ba0d3e229b0d992c68ed901afcd01d85ab28b97d9312dc4ced"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/aoscompose-linux-arm64"
        sha256 "5492c83d5a2a40ba0d3e229b0d992c68ed901afcd01d85ab28b97d9312dc4ced"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/aosguard-linux-arm64"
        sha256 "08e87200d0f8fe3d4d2748ca701f12ed8649976eca552632227db88ee6a9069b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1067.0/treehouse-linux-arm64"
        sha256 "57fabaed4beeaca64c486a6b3aee37266fd0627745a48e528253e5320bc1ac1c"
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
