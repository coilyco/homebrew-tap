class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1039.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/aos-darwin-arm64"
    sha256 "161a019e48cb953fc1798a5dd010ddab2e70af798dda9c941542e4410699652b"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/aoscompose-darwin-arm64"
      sha256 "161a019e48cb953fc1798a5dd010ddab2e70af798dda9c941542e4410699652b"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/aosguard-darwin-arm64"
      sha256 "98b39151f4795be1c081e15c42c1c4db57f946537bc22309ff4dae9d7a7da8c5"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "7e1f2f8b578c4a22727945e9b652164ce5c28322bb0db5786e1b56836a2ddc57"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/aos-linux-amd64"
      sha256 "f9dbf4480a481decebac15e73c6664068654389356f5cf72ec7f7f91a5080654"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/aoscompose-linux-amd64"
        sha256 "f9dbf4480a481decebac15e73c6664068654389356f5cf72ec7f7f91a5080654"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/aosguard-linux-amd64"
        sha256 "557feea4feee394671261d0d7a1d19a7bb7468de327f2215cfe51a9fbb290748"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/treehouse-linux-amd64"
        sha256 "abed62a821f88e7a8a8e73e920b941bd97437d7fd37167c0411226640b334b7f"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/aos-linux-arm64"
      sha256 "9eee9df1a015cc545e318e1d282ebcfacabdb2be6a06cc35cf00143fec23a3c9"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/aoscompose-linux-arm64"
        sha256 "9eee9df1a015cc545e318e1d282ebcfacabdb2be6a06cc35cf00143fec23a3c9"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/aosguard-linux-arm64"
        sha256 "8ef722515f671343e4acc5a1d881e244fbf4b573a94fc7435378c9fb4f31105c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1039.0/treehouse-linux-arm64"
        sha256 "0b0c65c137cfaee1972492a4925e69c0edfebbf8d0de5e1157559fd55adcace8"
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
