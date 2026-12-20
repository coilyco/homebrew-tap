class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.999.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/aos-darwin-arm64"
    sha256 "41407414ad206ef75caee908c6bd48bab6cfbe8e7aefa3f1327c0b13256c8d85"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/aoscompose-darwin-arm64"
      sha256 "41407414ad206ef75caee908c6bd48bab6cfbe8e7aefa3f1327c0b13256c8d85"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/aosguard-darwin-arm64"
      sha256 "dc730d9955cb3d0728019fb7350b0f541cfcc0cc07bbfaa4eab70cdbebe146f4"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ec47de163cf98ade075fda6e192300c1ad635f7d25480115873a6ed6a988bc28"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/aos-linux-amd64"
      sha256 "c6e1b6187e710229d49be3ef89d302f1ea75407454555a35e24c1710b57b0ced"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/aoscompose-linux-amd64"
        sha256 "c6e1b6187e710229d49be3ef89d302f1ea75407454555a35e24c1710b57b0ced"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/aosguard-linux-amd64"
        sha256 "a39fc2af4f38b53e1f2e090f84ebdeb92d98b5af96228db010524135b4efae68"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/treehouse-linux-amd64"
        sha256 "9b1e9221baa70f9bb61d12d3c6825fe2245cee940d5a855e9e101ce7f4a76409"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/aos-linux-arm64"
      sha256 "14ff0b6c6ee52e3cc60425279292a208a70cfabe8ba3cbf872c6b90f7302c13c"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/aoscompose-linux-arm64"
        sha256 "14ff0b6c6ee52e3cc60425279292a208a70cfabe8ba3cbf872c6b90f7302c13c"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/aosguard-linux-arm64"
        sha256 "067aba91c6e3aca5db381e51fff7fecd48b97ffa904443ba15382df478406047"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.999.0/treehouse-linux-arm64"
        sha256 "e682bb570367da22d02b4c2fb8a86ae94caf416ed0bf1a8b7c05bb89b5e51a6a"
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
