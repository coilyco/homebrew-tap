class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.918.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/aos-darwin-arm64"
    sha256 "09c1da04a4ce92a70cce5bc213b45e19df75cb0c27e8ad044bf71be96f2fb296"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/aoscompose-darwin-arm64"
      sha256 "09c1da04a4ce92a70cce5bc213b45e19df75cb0c27e8ad044bf71be96f2fb296"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/aosguard-darwin-arm64"
      sha256 "828e3c3cd5a855073bb46b55bbbdb1b416d76c981b4115a5f52195fac23f94ae"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2d06c1bd1ed08d5416bcd9cdf83dfa438bb710e65e6dadc68069f209a29bc975"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/aos-linux-amd64"
      sha256 "47b4b938e0c87ef2c23d0e1db96e24bf4b0a6a4daa8cc6db394ac469d12467cc"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/aoscompose-linux-amd64"
        sha256 "47b4b938e0c87ef2c23d0e1db96e24bf4b0a6a4daa8cc6db394ac469d12467cc"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/aosguard-linux-amd64"
        sha256 "959070597ad49dd2ad971221fb718d294ce163839d3417911b676f51e413eae5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/treehouse-linux-amd64"
        sha256 "8f58e7570d1207a4fde47f300f896842bc2db91514479202604418c1121c1df1"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/aos-linux-arm64"
      sha256 "eda2be6b862f8092c326336a8013882679cc46eecf659307284938af54924a1f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/aoscompose-linux-arm64"
        sha256 "eda2be6b862f8092c326336a8013882679cc46eecf659307284938af54924a1f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/aosguard-linux-arm64"
        sha256 "c29030b9499d84a0fd736c157c79e6cfa36e4d1ab1d12c78f658674a1db3879a"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.918.0/treehouse-linux-arm64"
        sha256 "6a29d8d462f5642dee96434aa86a3befa9c7f702451bebeffd7172f157400cdd"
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
