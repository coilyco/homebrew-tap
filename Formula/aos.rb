class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.884.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/aos-darwin-arm64"
    sha256 "8d9292f8790337b83747bce2f506173610d4a3f9c1ee871f9145808b8ad9c667"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/aoscompose-darwin-arm64"
      sha256 "8d9292f8790337b83747bce2f506173610d4a3f9c1ee871f9145808b8ad9c667"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/aosguard-darwin-arm64"
      sha256 "0c06457b8d9adffec62c5c0f2250a09d7924f08d3bf804662e682a54de981cce"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "f4a271dc4b8c75aa62faa5f94058634db12925080951b02619743aab75928a49"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/aos-linux-amd64"
      sha256 "8fcde969e34ca7a7fafd67f1a24cfcf7b7533d4c5fa22f332005fb1198f526ed"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/aoscompose-linux-amd64"
        sha256 "8fcde969e34ca7a7fafd67f1a24cfcf7b7533d4c5fa22f332005fb1198f526ed"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/aosguard-linux-amd64"
        sha256 "7dcf06107013157995e7a01225f99ff7cc2665948674674961066f2a57173729"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/treehouse-linux-amd64"
        sha256 "d38a56801ebedc64d26f1ce7002802a2a4e6a21310189397005825bac92b94bc"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/aos-linux-arm64"
      sha256 "c47ba7cb727d0c0ca8a95b05570e48853d187018202fb482cd0b0472df10ee3f"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/aoscompose-linux-arm64"
        sha256 "c47ba7cb727d0c0ca8a95b05570e48853d187018202fb482cd0b0472df10ee3f"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/aosguard-linux-arm64"
        sha256 "109a924b0cb63ba9b23e6e605830f9d9262efafe92fe688ad40aa6f797936ac0"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.884.0/treehouse-linux-arm64"
        sha256 "d98652698351e65a74b2dc9c46bd3c45b448dd56916a10ce5cb2b417fbff4f1b"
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
