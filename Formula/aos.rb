class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1118.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/aos-darwin-arm64"
    sha256 "e16ad8d35b471e0a4169e9e26dab5d5a41a9cd8ae32d2da5bcd2394496ed4460"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/aoscompose-darwin-arm64"
      sha256 "e16ad8d35b471e0a4169e9e26dab5d5a41a9cd8ae32d2da5bcd2394496ed4460"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/aosguard-darwin-arm64"
      sha256 "c23ab871d8a0c9adf37c15fb84f5bc26091c010bb16bf610e0591a405d63a917"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "cbb7e003efebb28fc70de48ee93a7d7e557a1e317ef7ca1622731dd7f4a7c63f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/aos-linux-amd64"
      sha256 "3a3b88e1a8d4e1740b6a31f445093796f28e59edcfe7c46049be5ca3b7bedafa"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/aoscompose-linux-amd64"
        sha256 "3a3b88e1a8d4e1740b6a31f445093796f28e59edcfe7c46049be5ca3b7bedafa"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/aosguard-linux-amd64"
        sha256 "8d4ab6bd320e0cfd99362d34fafd487683eaaa6aa59eebe35b09b6a0bc37e2f6"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/treehouse-linux-amd64"
        sha256 "079046555ba7639125e5cd029eb5e155735677d69ef04532c001de28cf924521"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/aos-linux-arm64"
      sha256 "0dea514e432f292fcd6b7e28f60a73c4d9aa012bab3865fb4c11d251f822b072"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/aoscompose-linux-arm64"
        sha256 "0dea514e432f292fcd6b7e28f60a73c4d9aa012bab3865fb4c11d251f822b072"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/aosguard-linux-arm64"
        sha256 "3bf335f5c040527fd372792c094fa19521077113d777439c8e111b63e865cce1"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1118.0/treehouse-linux-arm64"
        sha256 "5cb1b1effdfeaed229a705137ab455c53c92c1b73fd79dfe30fc7266d7c58406"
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
    # treectl is the command. treehouse and aterm are its aliases (COI-3338).
    bin.install_symlink bin/"treehouse" => "treectl"
    bin.install_symlink bin/"treehouse" => "aterm"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
