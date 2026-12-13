class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.832.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/aos-darwin-arm64"
    sha256 "fa4fce549667c4650ddc2cd63cf3129163a15eb4defe3c7102719bc7e3998e42"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/aoscompose-darwin-arm64"
      sha256 "fa4fce549667c4650ddc2cd63cf3129163a15eb4defe3c7102719bc7e3998e42"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/aosguard-darwin-arm64"
      sha256 "7f14e086f01871050f27839e42a6aea56e17fa4543999231396117b898e9e021"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "486e7745573d2a6bc07f327adf5b5ab67108c85ec8c3760d573883ce368e8a16"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/aos-linux-amd64"
      sha256 "07d680f15eed45db9933b8b2e54c1664407d11e6717d23ba0a191849afbe3bdc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/aoscompose-linux-amd64"
        sha256 "07d680f15eed45db9933b8b2e54c1664407d11e6717d23ba0a191849afbe3bdc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/aosguard-linux-amd64"
        sha256 "90b5ceb1899b126cbc56fc0a8d036e9aef27cd38015a4e056157dbc050fabcb5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/treehouse-linux-amd64"
        sha256 "c1ce4b76b4ac1b4add3f4e8b2a38877bb01dd9f01ac93827e669513eb272c392"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/aos-linux-arm64"
      sha256 "4d76f8acc97e5393200320148e11d6f342e74d24b08df203b0dc4a5f0c7184c3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/aoscompose-linux-arm64"
        sha256 "4d76f8acc97e5393200320148e11d6f342e74d24b08df203b0dc4a5f0c7184c3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/aosguard-linux-arm64"
        sha256 "0b576bd7058ba0094429f18c89a0c4ac48864d743e9fc08d17c32e6c977086f9"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.832.0/treehouse-linux-arm64"
        sha256 "2e169a5d1fa988d0defbc460b2096a2a877d8936aab1c31423a8f9648bf28525"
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
