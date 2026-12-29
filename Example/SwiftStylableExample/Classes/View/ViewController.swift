//
//  ViewController.swift
//  StylableTest
//
//  Created by Marcel Bloemendaal on 10/08/2017.
//  Copyright © 2017 Marcel Bloemendaal. All rights reserved.
//

import UIKit
import SwiftUI
import SwiftStylable

class ViewController: UIViewController, UITextViewDelegate {
	
    override func viewDidLoad() {
        super.viewDidLoad()

        let comparisonButton = UIBarButtonItem(title: "SwiftUI", primaryAction: UIAction(title: "SwiftUI") { [weak self] _ in
            self?.show(UIHostingController(rootView: StyleComparisonView()), sender: nil)
        })
        comparisonButton.tintColor = .white
        self.navigationItem.rightBarButtonItem = comparisonButton
	}

    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
}

