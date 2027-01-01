# GlassCounter

GlassCounter is a standalone SwiftUI glass button demo. **Archive** becomes **Undo**, and a soft fill crosses the button from left to right as the five-second undo window passes.

## Run on iPhone

Open `GlassCounter.xcodeproj` in Xcode and run the **GlassCounter** scheme on an iPhone or simulator. You can also open the **Archive Button** preview in `GlassCounterApp.swift`.

Tap **Archive**, then tap the same button within five seconds to undo. Let the countdown finish to see **Archived** briefly before the button resets.

## Source

- `GlassCounterApp.swift` centers the button and hosts the preview.
- `ArchiveButton.swift` handles the interaction, countdown, and spring transitions.
- `GlassButtonStyle.swift` draws the glass, press effect, and progress fill.

## 🔧 Requirements

- iOS 26.0 or later for iPhone
- Xcode with the iOS 26 SDK or later

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request. For major changes, please open an issue first to discuss what you would like to change.

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Inspired by modern glass morphism design trends
- Built with SwiftUI's powerful animation system
- Thanks to the SwiftUI community for design inspiration

## 📞 Support

If you have any questions or run into issues, please open an issue on GitHub or reach out via:

- Twitter: [@Vraj247](https://x.com/Vraj247)

---

⭐ If you found this project helpful, please consider giving it a star on GitHub!
