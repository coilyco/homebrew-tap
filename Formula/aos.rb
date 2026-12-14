class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.911.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/aos-darwin-arm64"
    sha256 "7c80695b96e98e70036e8872676d1ce48bea532ef380b145c567a1bb2bbb9d63"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/aoscompose-darwin-arm64"
      sha256 "7c80695b96e98e70036e8872676d1ce48bea532ef380b145c567a1bb2bbb9d63"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/aosguard-darwin-arm64"
      sha256 "f178f6bc02066edf46cd0e1514640ac547c50f5d3825ec4a3727cf79e647411c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "2a30a8a293eda5eab259db9191574bc6a65d0789dc607b6d60040e3fcea11c67"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/aos-linux-amd64"
      sha256 "95f484d8e087f4e635ad3e1e71d0eb9245332d26bd4073a362f104cd625b167c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/aoscompose-linux-amd64"
        sha256 "95f484d8e087f4e635ad3e1e71d0eb9245332d26bd4073a362f104cd625b167c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/aosguard-linux-amd64"
        sha256 "4b8895443df6d98845b9e34c82e0a714c913f31339e714ff061b5f3ac17cb0a3"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/treehouse-linux-amd64"
        sha256 "dbecc92dca693f721fddb4f30d7b852dd5a89a1474b044eda3b0ef48939bdeb6"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/aos-linux-arm64"
      sha256 "3a46637410b9bbc8832a274043405b62d1ff8953da9b01386d745c351559367e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/aoscompose-linux-arm64"
        sha256 "3a46637410b9bbc8832a274043405b62d1ff8953da9b01386d745c351559367e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/aosguard-linux-arm64"
        sha256 "68dce914badc88c9ce7475dd0e913f059228d311ff2d56c2087aab463d36d336"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.911.0/treehouse-linux-arm64"
        sha256 "52a0ae4038b1aa897e1604e05041e51cf6aa54a697236b1a67b8305cdd4d0a11"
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
