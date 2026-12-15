class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.962.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/aos-darwin-arm64"
    sha256 "bea8b34a5bd39cb601fadf55ac47876c169305d0ef080f2bc9a69d12800ae6e5"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/aoscompose-darwin-arm64"
      sha256 "bea8b34a5bd39cb601fadf55ac47876c169305d0ef080f2bc9a69d12800ae6e5"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/aosguard-darwin-arm64"
      sha256 "a5fb0015648e1d592fe355cff987ec4b092e3706661e3ceef19e8525cf3c0faa"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "0fe699b819baa3f7348514fc8bfb6cb5bdab5baa4faf0c03f072fdd35fd33b02"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/aos-linux-amd64"
      sha256 "0e08401a3e3cc72ce58999de48707e9406ab435fad9dd2e401929f131ec6975e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/aoscompose-linux-amd64"
        sha256 "0e08401a3e3cc72ce58999de48707e9406ab435fad9dd2e401929f131ec6975e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/aosguard-linux-amd64"
        sha256 "13051e2f330e358badd3140e0ce189f01ee6ceaff98eefa6f7c83bfeb1186e24"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/treehouse-linux-amd64"
        sha256 "1ba746d60f656566c9e1aa1c54f1dbe57c7afe4c1d2b620cacd1a2f290452ee8"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/aos-linux-arm64"
      sha256 "4032091571ffb1cddf46117884272178554e1e4638e13b9633fe0787c3ce60b0"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/aoscompose-linux-arm64"
        sha256 "4032091571ffb1cddf46117884272178554e1e4638e13b9633fe0787c3ce60b0"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/aosguard-linux-arm64"
        sha256 "d5a33cb33fbfc4128c04ef67e699c57a30418ebf4d7c51f99bbdf1a6ab7ecabc"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.962.0/treehouse-linux-arm64"
        sha256 "e6b97deeb2614b0ffa45a4f54d9e0b466fd1030e90ea850d777e599d6879ff02"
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
