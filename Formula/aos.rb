class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.877.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/aos-darwin-arm64"
    sha256 "f8d58f8c27a5cea6b1efa9f4376210d3020c5045a57b771032a451181c95cb50"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/aoscompose-darwin-arm64"
      sha256 "f8d58f8c27a5cea6b1efa9f4376210d3020c5045a57b771032a451181c95cb50"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/aosguard-darwin-arm64"
      sha256 "37d21ce09b6f91cde94669f0badf02e2bd25a0cbe4eda9461a38868dc561622b"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "514fb8228a9f2442deec6220abeecf5dfd07f8a2e3865b168e7fe3262098dac9"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/aos-linux-amd64"
      sha256 "f3f6d7a0361d4536ec52ca11c72e0d53d29113452f756c422f6927645408ca9d"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/aoscompose-linux-amd64"
        sha256 "f3f6d7a0361d4536ec52ca11c72e0d53d29113452f756c422f6927645408ca9d"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/aosguard-linux-amd64"
        sha256 "394c905edd59fb633d6f7f25223607907d790a26004e9115fc39946a4a8abec4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/treehouse-linux-amd64"
        sha256 "79225ab9be69de5a6241b498a2281ee758bea2339e5c545519d64f3b27ad8d89"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/aos-linux-arm64"
      sha256 "48bbb8cb5841efceaca189846753711704f1b096a50c14aae1d0a7a269c03210"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/aoscompose-linux-arm64"
        sha256 "48bbb8cb5841efceaca189846753711704f1b096a50c14aae1d0a7a269c03210"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/aosguard-linux-arm64"
        sha256 "71906b82528f8fa5600660e6acad2fb06b5c7eb40a97ec781a51bb3410efbbdd"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.877.0/treehouse-linux-arm64"
        sha256 "f710e6db2c7291db27ff807f57fdb5614d948510807f3955793c1d8943b69d42"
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
