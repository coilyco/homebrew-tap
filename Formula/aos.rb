class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.692.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aos-darwin-arm64"
    sha256 "49706cc474df2ea81ba407f660a0a8d6f6ad5b899fdc48fc5db74c7cb64d8811"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aoscompose-darwin-arm64"
      sha256 "49706cc474df2ea81ba407f660a0a8d6f6ad5b899fdc48fc5db74c7cb64d8811"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aosguard-darwin-arm64"
      sha256 "9076fdcb0a1fd1c48aa4ae9978772805d21f8b4085c1cf0068e98a0fb74ef86e"
    end
    resource "aterm" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aterm-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "1ea34de4ef036ccdd6bc8a1d954901de55536d51d5dfbe23bc94ae405503e54f"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aos-linux-amd64"
      sha256 "8806b1ce7b0726aa4752eaecd7937b050e76825f2cbf48c500d4b831568fc6cb"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aoscompose-linux-amd64"
        sha256 "8806b1ce7b0726aa4752eaecd7937b050e76825f2cbf48c500d4b831568fc6cb"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aosguard-linux-amd64"
        sha256 "001985feeb0b9862b507764bfd83f0f2f75ddc8fdd62372bf08e06e10045cc22"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aterm-linux-amd64"
        sha256 "daaa5500a083b903222a541b2103cab61b41d25718c4ccd1904058135aaa6e86"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aos-linux-arm64"
      sha256 "778457ff641fa361c170c9427ce2091fd4ad47457753efd267948f7c01b770ab"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aoscompose-linux-arm64"
        sha256 "778457ff641fa361c170c9427ce2091fd4ad47457753efd267948f7c01b770ab"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aosguard-linux-arm64"
        sha256 "a2863b906f0b463976c50eb4ab8d583b8ba0ce4ad44a530c880b006628ad37e5"
      end
      resource "aterm" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.692.0/aterm-linux-arm64"
        sha256 "c20987cdee7c0a294674ed5d2b9bda334eec5c599245f5489ed76322f9cb3258"
      end
    end
  end

  def install
    bin.install Dir["aos-*"].first => "aos"
    resource("aoscompose").stage { bin.install Dir["aoscompose-*"].first => "aoscompose" }
    bin.install_symlink bin/"aoscompose" => "aoscomposed"
    resource("aosguard").stage { bin.install Dir["aosguard-*"].first => "aosguard" }
    # macOS installs the signed bundle, whole (:nounzip) because a stage would
    # step into it, and links bin/aterm to its executable. See docs/aos-cli.md.
    if OS.mac?
      resource("aterm").stage do
        system "tar", "-xzf", Dir["*.tar.gz"].first, "-C", prefix
      end
      bin.install_symlink prefix/"Treehouse.app/Contents/MacOS/aterm"
    else
      resource("aterm").stage { bin.install Dir["aterm-*"].first => "aterm" }
    end
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/aos version")
    assert_match version.to_s, shell_output("#{bin}/aoscompose version")
    assert_match version.to_s, shell_output("#{bin}/aoscomposed version")
    assert_match version.to_s, shell_output("#{bin}/aosguard --version")
    assert_match version.to_s, shell_output("#{bin}/aterm --version")
  end
end
