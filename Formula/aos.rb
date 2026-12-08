class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.772.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/aos-darwin-arm64"
    sha256 "314ac80d24d9107f6ad3e77a1abbf9a9a8a991ed077297dd5072f36aabe1d7b4"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/aoscompose-darwin-arm64"
      sha256 "314ac80d24d9107f6ad3e77a1abbf9a9a8a991ed077297dd5072f36aabe1d7b4"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/aosguard-darwin-arm64"
      sha256 "80d45fe922454ed18532920823ba8d3d0460ed8583c58d1d728eb58a0c7ad82e"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "d573493dcad5b0e4cead4fbea3cdbeda4c23461d6bdd9e70177813e4fbceed82"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/aos-linux-amd64"
      sha256 "c7272ef175b6ef82f6dc847e36a2296d0365df48fb21ac642974b03d550cd213"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/aoscompose-linux-amd64"
        sha256 "c7272ef175b6ef82f6dc847e36a2296d0365df48fb21ac642974b03d550cd213"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/aosguard-linux-amd64"
        sha256 "2a8dc0c238768d7f3d97aa956823c11968d203864322d1edd9998505aefeef97"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/treehouse-linux-amd64"
        sha256 "eae10a40b7f55256e550711fc6e6fd88222cdbda1afb44995a57d2908fababec"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/aos-linux-arm64"
      sha256 "080da792b8aaa21dc8bf480713c8e826d79d427098caf130f3425fb257545a18"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/aoscompose-linux-arm64"
        sha256 "080da792b8aaa21dc8bf480713c8e826d79d427098caf130f3425fb257545a18"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/aosguard-linux-arm64"
        sha256 "fca0f09a4d9e77ec318e7d2c9484dfc1daa538a5c5c52a63e5d0298ee3564140"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.772.0/treehouse-linux-arm64"
        sha256 "92a4e315150b8a30830774b2ae45c3e06bdd48e83234637375eabd8f5c304b33"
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
