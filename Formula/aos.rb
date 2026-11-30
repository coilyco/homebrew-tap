class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.723.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/aos-darwin-arm64"
    sha256 "07989ddaf8684b4eda287f0b3f19b03701baa17f4a16acef5f5aad0daa23e5a5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/aoscompose-darwin-arm64"
      sha256 "07989ddaf8684b4eda287f0b3f19b03701baa17f4a16acef5f5aad0daa23e5a5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/aosguard-darwin-arm64"
      sha256 "abc729637401bc41875ac1dd41fa688df7480e4df628bcdb277a1799d7756605"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "51fd67521ac377238d4bc718e9cfe96ec5a0738b7cb0de32d5f064353553aef3"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/aos-linux-amd64"
      sha256 "2045c6c4ac45ba6f47c099e9b421cc6c14bd57c74f7e2012bb307b0550688bdd"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/aoscompose-linux-amd64"
        sha256 "2045c6c4ac45ba6f47c099e9b421cc6c14bd57c74f7e2012bb307b0550688bdd"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/aosguard-linux-amd64"
        sha256 "d6872af5976a602560f736fe5804040e76f2e92b22065a4cb4f2a772c3562808"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/treehouse-linux-amd64"
        sha256 "92183bd498fcb9f5afe808fef774fd5be28b51500e25e06a6d218381327cdd23"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/aos-linux-arm64"
      sha256 "06462556e6bd8c056baa4ac47e2fa36380c939a541ce80a10954eadf4a401c88"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/aoscompose-linux-arm64"
        sha256 "06462556e6bd8c056baa4ac47e2fa36380c939a541ce80a10954eadf4a401c88"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/aosguard-linux-arm64"
        sha256 "40f708b94a2f8105b781c439b5e5fe85e03d1d5a31f9161542f093671913fd9b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.723.0/treehouse-linux-arm64"
        sha256 "33518e6d29bfb531ee4782cc6928d83b90be90196fdea129ddd93878d3008d69"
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
