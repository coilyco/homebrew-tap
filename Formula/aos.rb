class Aos < Formula
  desc "Agent runtime composition root for Agentic OS"
  homepage "https://github.com/coilyco/agentic-os"
  version "0.1161.0"
  license "MIT"

  on_macos do
    depends_on arch: :arm64
    url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/aos-darwin-arm64"
    sha256 "d52054fa7ff0348acc0e83645eae23c8fbaca422f2cff0f69fbf3e9bc897dfef"
    resource "aoscompose" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/aoscompose-darwin-arm64"
      sha256 "d52054fa7ff0348acc0e83645eae23c8fbaca422f2cff0f69fbf3e9bc897dfef"
    end
    resource "aosguard" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/aosguard-darwin-arm64"
      sha256 "a5a41669551f1ee82e1a5d3a0e7d66b5668f33dbb831c62948ef576a00f461fc"
    end
    resource "treehouse" do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/treehouse-darwin-arm64.app.tar.gz", using: :nounzip
      sha256 "ccd429103edc0dfeb6b3a452f3d7972bb982ba633dd3bafdf17fe9fafdff8f4d"
    end
  end
  on_linux do
    on_intel do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/aos-linux-amd64"
      sha256 "b6daa6d5c999927650c134d9540a81307922c33844843d79b6e8c3b26e02537b"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/aoscompose-linux-amd64"
        sha256 "b6daa6d5c999927650c134d9540a81307922c33844843d79b6e8c3b26e02537b"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/aosguard-linux-amd64"
        sha256 "796778a730500888d33b243331360233d345fbc83aac6a53ae51a52052b15ec4"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/treehouse-linux-amd64"
        sha256 "512bcb180e7678259df8ec668abe01385e2df8de37d850f1d65b7f56699e5dc3"
      end
    end
    on_arm do
      url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/aos-linux-arm64"
      sha256 "84fb369924efb9bb61fe5572045ede89d960f91a6a9c3cfd0dad7e833c9c0817"
      resource "aoscompose" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/aoscompose-linux-arm64"
        sha256 "84fb369924efb9bb61fe5572045ede89d960f91a6a9c3cfd0dad7e833c9c0817"
      end
      resource "aosguard" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/aosguard-linux-arm64"
        sha256 "c7257b08fdee35f5f91f9c5ab9b7ec6e3d6a9a737153ab408b2cbb3455d8df4b"
      end
      resource "treehouse" do
        url "https://github.com/coilyco/agentic-os/releases/download/aos-v0.1161.0/treehouse-linux-arm64"
        sha256 "7c63d5d2fd2c5df8fedab64766bddc24011eb2dd22d1eae5f81e88496b1daf6b"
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
