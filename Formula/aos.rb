class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1216.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/aos-darwin-arm64"
    sha256 "dfa290acde9c8d205ec99bb820304554630251671fa0ff46fccdb3ff74d20813"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/aoscompose-darwin-arm64"
      sha256 "dfa290acde9c8d205ec99bb820304554630251671fa0ff46fccdb3ff74d20813"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/aosguard-darwin-arm64"
      sha256 "4e9de472a4b5b10aacf56cfe087fe10e682519b6e55b93fca680d1a5109ab2d0"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "94d9065b85f65ec9d2ed29a708b97ba864eea148e9faf738e0e4942a78f1e6cb"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/aos-linux-amd64"
      sha256 "5cad6951331cfc05d4b070cca09b3ae3b2bd1210676399119f055f4d24a19fde"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/aoscompose-linux-amd64"
        sha256 "5cad6951331cfc05d4b070cca09b3ae3b2bd1210676399119f055f4d24a19fde"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/aosguard-linux-amd64"
        sha256 "ae2815e74d2d28be56f7e65fd240cc32341aeed55b9fd8225cb045c741dcc92c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/treehouse-linux-amd64"
        sha256 "a96a4f86c7a53e6d08b690df85d80f59ed06977825ab68b7db00639eb9e80b10"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/aos-linux-arm64"
      sha256 "730d9bd734c4459422c47da091a891b4963b3300cf6d326636f4bbf3d6e5db94"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/aoscompose-linux-arm64"
        sha256 "730d9bd734c4459422c47da091a891b4963b3300cf6d326636f4bbf3d6e5db94"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/aosguard-linux-arm64"
        sha256 "d1ce8dc8c452e3a1f16cc34a3d6c34d3803a5fe4122ad72f1e64d6f6a661ec9f"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1216.0/treehouse-linux-arm64"
        sha256 "cba14aad605be72d9e76a3f913a85a0f897cd84f8185180a0e16d5edcbb559c8"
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
    # treectl is the command and treehouse its alias. The aterm link ended with the
    # alias window (COI-4022).
    bin.install_symlink bin/"treehouse" => "treectl"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/treectl --version")
    assert_match version.to_s, shell_output("#{bin}/treehouse --version")
  end
end
