class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1061.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/aos-darwin-arm64"
    sha256 "df4945b42201375a486e5d972bd2150b6840ca29a575453de4d594be0e6973bf"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/aoscompose-darwin-arm64"
      sha256 "df4945b42201375a486e5d972bd2150b6840ca29a575453de4d594be0e6973bf"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/aosguard-darwin-arm64"
      sha256 "88a94915078e98a81be894cd967da95d46116b1ae87ba77edbd0c5a2e58d890c"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "38aee78d7222732277d3dc4877ee19f581254e11701a0b433892213aca9d48d9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/aos-linux-amd64"
      sha256 "d4554a064871efebf5e3b45107bdf1eebb634bc30a45cd21fc1950cbd3b7a662"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/aoscompose-linux-amd64"
        sha256 "d4554a064871efebf5e3b45107bdf1eebb634bc30a45cd21fc1950cbd3b7a662"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/aosguard-linux-amd64"
        sha256 "59e3c70fa1b4fa3512e00a58507c9b8e027d92f9562bc47240128be6033e74c5"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/treehouse-linux-amd64"
        sha256 "a009106ec9f52a3a99c498002efccc19bc071a4c237959cf1c5a0f40cf758675"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/aos-linux-arm64"
      sha256 "31b5dc63c35c9a42b5c8a39e60b97f9b2c3f5ef8e762e62639b48131e343e70f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/aoscompose-linux-arm64"
        sha256 "31b5dc63c35c9a42b5c8a39e60b97f9b2c3f5ef8e762e62639b48131e343e70f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/aosguard-linux-arm64"
        sha256 "88bddd94ddeff860a1863422dc4169f4b4fccc6e7a2721488c7d4f51853282f8"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1061.0/treehouse-linux-arm64"
        sha256 "0e537c5e9bb10810eb778619fecdd706b8694388276639caaba8c319fed8306b"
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
