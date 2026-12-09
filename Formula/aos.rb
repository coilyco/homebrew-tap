class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.792.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/aos-darwin-arm64"
    sha256 "d67fa3788b2b30027e2fd5d94bf6de2252320248dde8b7b36261ed6c8006749d"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/aoscompose-darwin-arm64"
      sha256 "d67fa3788b2b30027e2fd5d94bf6de2252320248dde8b7b36261ed6c8006749d"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/aosguard-darwin-arm64"
      sha256 "5bc500dc57418e621421f13c353b33d9ae3a3620fe3e752c7073df3bcb61d6a5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "57f10a0417a23e9bde6a8395b5261dc89a0e6097ed7f47aa5302a2c8d9dbca6d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/aos-linux-amd64"
      sha256 "f89350a08fdab9a68486c15149efae0cfd4526ed744461070b0c2bb5cc92dad3"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/aoscompose-linux-amd64"
        sha256 "f89350a08fdab9a68486c15149efae0cfd4526ed744461070b0c2bb5cc92dad3"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/aosguard-linux-amd64"
        sha256 "3f8febe18c5d3690b316464d92d52237f6833d3679f0c5423a61d170a2c755b7"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/treehouse-linux-amd64"
        sha256 "1520fad66e645d07e61091315fa50f5876c47b7b14446b7737a01a0dcac9e0d4"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/aos-linux-arm64"
      sha256 "fdcb7a7792db74702fd904acd300c4f0c0536ec9b00da5f2008ab47830db54f8"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/aoscompose-linux-arm64"
        sha256 "fdcb7a7792db74702fd904acd300c4f0c0536ec9b00da5f2008ab47830db54f8"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/aosguard-linux-arm64"
        sha256 "6a9a1231a7707d7e2913641204b051ba608224a7a3b6b7c51d42c759b277e4d4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.792.0/treehouse-linux-arm64"
        sha256 "84b059b6ccb2b61041d0eec4f57b75dddefb1662e8a709bb51da033a9df6190b"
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
