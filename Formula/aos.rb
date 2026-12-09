class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.801.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/aos-darwin-arm64"
    sha256 "1020d2677cf533dc3d31bb41f5ac9a33022785f773a46747b50a57db07dc0bf8"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/aoscompose-darwin-arm64"
      sha256 "1020d2677cf533dc3d31bb41f5ac9a33022785f773a46747b50a57db07dc0bf8"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/aosguard-darwin-arm64"
      sha256 "cc0d35732eff8377da860dd35410937fc5553fcf9ae72f039c16720f81737bf9"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "fe63e4ac1818efe6a90c1ab178f213f44a0b85e86b42ef8dd0d86c9cfe83bb46"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/aos-linux-amd64"
      sha256 "7b67571cecafa6a3f0a7b4ed3e946667db3e074a377ee34a19fbeba2e71a11cb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/aoscompose-linux-amd64"
        sha256 "7b67571cecafa6a3f0a7b4ed3e946667db3e074a377ee34a19fbeba2e71a11cb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/aosguard-linux-amd64"
        sha256 "d50f055420eec95e0ba32189adb54ff60761ab79c563437d9cb6511eb7d3e39e"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/treehouse-linux-amd64"
        sha256 "4a0c9d30e0f03a2b5de725e014dc97a6dc244b562b6233a9e4c017917d51fd98"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/aos-linux-arm64"
      sha256 "40a78a6ec32fac1a03157ad16ca337c8ed631dd66e5c8591ebd6772a002a51e8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/aoscompose-linux-arm64"
        sha256 "40a78a6ec32fac1a03157ad16ca337c8ed631dd66e5c8591ebd6772a002a51e8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/aosguard-linux-arm64"
        sha256 "dbb45e4e22c074e2dfcc6e5acce4f3f83522b2d4b84cf7875665e9df5f3a9560"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.801.0/treehouse-linux-arm64"
        sha256 "328101580bda2eed344033c4488b9919daea49402b15227e5500088ebc26c607"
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
