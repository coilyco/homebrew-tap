class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.743.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/aos-darwin-arm64"
    sha256 "29d42e7989e4bef5d373745d11286fcf68852f141db5d7e01706e19e67fff102"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/aoscompose-darwin-arm64"
      sha256 "29d42e7989e4bef5d373745d11286fcf68852f141db5d7e01706e19e67fff102"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/aosguard-darwin-arm64"
      sha256 "2fb4a337e11a9d75e6584e11b3dd3b6afb2312c72573a86b0f7b81a85201dce1"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "4b51ca9791e0c594ff045f093285fb033363e8de6e4d9215fa94be55d6e7f545"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/aos-linux-amd64"
      sha256 "408a6f6e3c03bd1a92fed0e08bdb82b937c0a37b923c2ea69a204a780e1b6c5e"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/aoscompose-linux-amd64"
        sha256 "408a6f6e3c03bd1a92fed0e08bdb82b937c0a37b923c2ea69a204a780e1b6c5e"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/aosguard-linux-amd64"
        sha256 "57601ff75de31d62ca98d4a4c25a049ba45ce58f25e43e9ec8f06400a044d614"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/treehouse-linux-amd64"
        sha256 "372d8980b28cf41d6b010fb78de1595574c538ae8a27f4bef4e47c9db573092d"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/aos-linux-arm64"
      sha256 "92d5743a0941bb24a6d0c1236a144cac40b2d43fa2a9f7df34ae87d7939878cf"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/aoscompose-linux-arm64"
        sha256 "92d5743a0941bb24a6d0c1236a144cac40b2d43fa2a9f7df34ae87d7939878cf"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/aosguard-linux-arm64"
        sha256 "e3f5321de561efeba2f0e97e7327dee005b59ae59db43eac416dd5a5ed79d95c"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.743.0/treehouse-linux-arm64"
        sha256 "817d24a9d6a4218a71665f5f6c659416364f8e14781ad1c5dd121d82fa0411d9"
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
